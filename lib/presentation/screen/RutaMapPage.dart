import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app_transporte/data/models/rutaResponde.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';

import 'package:geolocator/geolocator.dart' as geo;
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';


class RutaMapPage extends StatefulWidget {
  const RutaMapPage({super.key});

  @override
  State<RutaMapPage> createState() => _RutaMapPageState();
}

class _RutaMapPageState extends State<RutaMapPage> {
  MapboxMap? mapboxMap;
  Rutaresponse? _rutaResponse;
  PolylineAnnotationManager? _polylineAnnotationManager;
  PointAnnotationManager? _userAnnotationManager;
  PointAnnotation? _userMarker;
  Uint8List? _userIconData;
  Uint8List? _rotatedUserIcon;
  StreamSubscription<geo.Position>? _positionSubscription;
  double? _heading;
  Point? _userPosition;

  @override
  void initState() {
    super.initState();
    _loadUserIcon();
    _startCompassListener();
    _loadRutaJson();
  }

  Future<void> _loadRutaJson() async {
    final jsonStr = await rootBundle.loadString('assets/ruta.json');
    final jsonMap = jsonDecode(jsonStr);
    setState(() {
      _rutaResponse = Rutaresponse.fromJson(jsonMap);
    });
  }

  Future<void> _loadUserIcon() async {
    final ByteData byteData = await rootBundle.load('assets/location-start.png');
    _userIconData = byteData.buffer.asUint8List();
    _rotatedUserIcon = _userIconData;
  }

  void _startCompassListener() {
    FlutterCompass.events?.listen((event) async {
      if (event.heading != null) {
        _heading = event.heading!;
        await _updateUserIconRotation();
      }
    });
  }

  Future<void> _updateUserIconRotation() async {
    if (_userIconData == null || _heading == null) return;

    final rotatedIcon = await rotateAndChangeColor(
      _userIconData!,
      _heading!,
      const Color(0xFFFFFFFF),
    );

    _rotatedUserIcon = rotatedIcon;

    if (_userMarker != null && _userAnnotationManager != null && _userPosition != null) {
      await _userAnnotationManager?.delete(_userMarker!);

      _userMarker = await _userAnnotationManager?.create(
        PointAnnotationOptions(
          geometry: _userPosition!,
          image: _rotatedUserIcon,
          iconSize: 1.5,
        ),
      );
    }
  }

  Future<Uint8List> rotateAndChangeColor(Uint8List imageData, double angle, Color color) async {
    ui.Codec codec = await ui.instantiateImageCodec(imageData);
    ui.FrameInfo frame = await codec.getNextFrame();
    ui.Image image = frame.image;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final paint = Paint();

    final center = Offset(image.width / 2, image.height / 2);

    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle * (3.1415927 / 180));
    canvas.translate(-center.dx, -center.dy);
    canvas.drawImage(image, Offset.zero, paint);

    paint.colorFilter = ColorFilter.mode(color, BlendMode.srcATop);
    canvas.drawImage(image, Offset.zero, paint);

    final picture = recorder.endRecording();
    final transformedImage = await picture.toImage(image.width, image.height);
    final byteData = await transformedImage.toByteData(format: ui.ImageByteFormat.png);

    return byteData!.buffer.asUint8List();
  }

  Future<void> _startUserLocationStream() async {
    final permission = await geo.Geolocator.requestPermission();
    final isEnabled = await geo.Geolocator.isLocationServiceEnabled();
    if (!isEnabled || permission == geo.LocationPermission.denied) return;

    _positionSubscription = geo.Geolocator.getPositionStream(
      locationSettings: const geo.LocationSettings(
        accuracy: geo.LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((position) async {
      final userPoint = Point(coordinates: Position(position.longitude, position.latitude));
      _userPosition = userPoint;

      if (_userMarker != null) {
        await _userAnnotationManager?.delete(_userMarker!);
      }

      _userMarker = await _userAnnotationManager?.create(
        PointAnnotationOptions(
          geometry: userPoint,
          image: _rotatedUserIcon ?? _userIconData!,
          iconSize: 1.5,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final centro = _rutaResponse?.matchings.first.geometry?.coordinates.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Ruta desde JSON')),
      body: _rutaResponse == null
          ? const Center(child: CircularProgressIndicator())
          : MapWidget(
              key: const ValueKey("rutaMapWidget"),
              styleUri: "mapbox://styles/mapbox/streets-v12",
              cameraOptions: CameraOptions(
                center: centro != null
                    ? Point(coordinates: Position(centro[0], centro[1]))
                    : Point(coordinates: Position(0, 0)),
                zoom: 14.0,
              ),
              onMapCreated: (controller) {
                mapboxMap = controller;
              },
              onStyleLoadedListener: (style) async {
                try {
                  await Future.delayed(const Duration(milliseconds: 300));
                  _polylineAnnotationManager = await mapboxMap!.annotations.createPolylineAnnotationManager();
                  _userAnnotationManager = await mapboxMap!.annotations.createPointAnnotationManager();
                  await _drawRutaPolyline();
                  await _startUserLocationStream();
                } catch (e) {
                  debugPrint('Error cargando estilo: $e');
                }
              },
            ),
    );
  }

  Future<void> _drawRutaPolyline() async {
    final coords = _rutaResponse?.matchings.first.geometry?.coordinates;
    if (coords == null || coords.isEmpty) return;

    final puntos = coords.map((e) => Position(e[0], e[1])).toList();

    await _polylineAnnotationManager?.create(
      PolylineAnnotationOptions(
        geometry: LineString(coordinates: puntos),
        lineColor: 0xFF4287F5,
        lineWidth: 6.0,
        lineJoin: LineJoin.ROUND,
        lineOpacity: 0.9,
      ),
    );
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }
}
