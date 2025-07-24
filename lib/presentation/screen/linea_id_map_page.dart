// presentation/pages/linea_id_map_page.dart

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app_transporte/data/datasources/guardarUbicacion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/linea_id_entity.dart';
import 'dart:async';
import 'package:geolocator/geolocator.dart' as geo;

class LineaIdMapPage extends StatefulWidget {
  final LineaIdEntity linea;

  const LineaIdMapPage({super.key, required this.linea});

  @override
  State<LineaIdMapPage> createState() => _LineaIdMapPageState();
}

class _LineaIdMapPageState extends State<LineaIdMapPage> {
  MapboxMap? mapboxMap;
  PolylineAnnotationManager? _polylineAnnotationManager;
  CircleAnnotationManager? _circleAnnotationManager;
  PointAnnotationManager? _userAnnotationManager;
  PointAnnotation? _userMarker;
  StreamSubscription<geo.Position>? _positionSubscription;
  double? _heading; // Guarda la orientación actual del dispositivo
  Uint8List? _rotatedUserIcon; // Icono rotado para mostrar
  Uint8List? _userIconData; // Imagen base sin rotar
  Point? _userPosition;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _loadUserIcon();

    _startCompassListener();
  }

  void _startCompassListener() {
    FlutterCompass.events?.listen((event) async {
      if (event.heading != null) {
        setState(() {
          _heading = event.heading!;
        });
        await _updateUserIconRotation();
      }
    });
  }

  Future<void> _updateUserIconRotation() async {
    if (_userIconData == null || _userMarker == null) return;

    final rotatedIcon = await rotateAndChangeColor(
      _userIconData!,
      _heading ?? 0,
      const Color(0xFFFFFFFF),
    );

    _rotatedUserIcon = rotatedIcon;

    final updatedMarker = PointAnnotation(
      id: _userMarker!.id,
      geometry: _userMarker!.geometry,
      image: _rotatedUserIcon,
      iconSize: 1.5,
    );

    await _userAnnotationManager?.update(updatedMarker);
    _userMarker = updatedMarker; // 🔄 Reasignar la referencia
  }

  Future<Uint8List> rotateAndChangeColor(
    Uint8List imageData,
    double angle,
    Color color,
  ) async {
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

    //paint.colorFilter = ColorFilter.mode(color, BlendMode.srcATop);
    canvas.drawImage(image, Offset.zero, paint);

    final picture = recorder.endRecording();
    final transformedImage = await picture.toImage(image.width, image.height);
    final byteData = await transformedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );

    return byteData!.buffer.asUint8List();
  }

  Future<void> _loadUserIcon() async {
    final ByteData byteData = await rootBundle.load(
      'assets/icon_conductor.png',
    );
    _userIconData = byteData.buffer.asUint8List();
    _rotatedUserIcon = _userIconData; // Inicialmente sin rotar
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ruta de Linea"),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showLineaInfo,
          ),
          IconButton(onPressed: ()async{
            await Supabase.instance.client.auth.signOut();
    // Redirigir al login, limpiar navegación, etc.
    Navigator.of(context).pushReplacementNamed('/login');
          }, icon: Icon(Icons.delete))
        ],
      ),
      body: _buildMapWithData(),
    );
  }

  Widget _buildMapWithData() {
    // Obtener el primer punto como centro del mapa si existe
    final firstPoint =
        widget.linea.geometriaCompleta?.coordinates?.isNotEmpty == true
            ? widget.linea.geometriaCompleta!.coordinates!.first
            : null;

    return MapWidget(
      key: const ValueKey("lineaMapWidget"),
      styleUri: "mapbox://styles/mapbox/streets-v12",

      cameraOptions: CameraOptions(
        center:
            firstPoint != null
                ? Point(coordinates: Position(firstPoint[0], firstPoint[1]))
                : Point(coordinates: Position(0, 0)),
        zoom: firstPoint != null ? 12.0 : 1.0,
      ),
      onMapCreated: (controller) {
        mapboxMap = controller;
      },
      onStyleLoadedListener: (styleLoadedEventData) async {
        try {
          await Future.delayed(const Duration(milliseconds: 300));

          _polylineAnnotationManager =
              await mapboxMap!.annotations.createPolylineAnnotationManager();
          _circleAnnotationManager =
              await mapboxMap!.annotations.createCircleAnnotationManager();

          await _drawLineaGeometry();
          _userAnnotationManager =
              await mapboxMap!.annotations.createPointAnnotationManager();
          // Antes de crear nueva suscripción, cancela la anterior si existe
          if (_positionSubscription != null) {
            await _positionSubscription?.cancel();
            _positionSubscription = null;
          }
          await _startUserLocationStream(); // Inicia el stream de ubicación
        } catch (e, stackTrace) {
          debugPrint("Error al cargar el mapa: $e");
          debugPrint(stackTrace.toString());
        }
      },
    );
  }

  Future<void> _startUserLocationStream() async {
    // Verificar permisos
    final permission = await geo.Geolocator.checkPermission();
    if (permission == geo.LocationPermission.denied ||
        permission == geo.LocationPermission.deniedForever) {
      await geo.Geolocator.requestPermission();
    }

    final isEnabled = await geo.Geolocator.isLocationServiceEnabled();
    if (!isEnabled) return;

    // Escuchar cambios de ubicación
    _positionSubscription = geo.Geolocator.getPositionStream(
      locationSettings: const geo.LocationSettings(
        accuracy: geo.LocationAccuracy.high,
        distanceFilter: 10,
      ),
    ).listen((geo.Position position) async {
      _onPositionUpdate(position);

      final userPoint = Point(
        coordinates: Position(position.longitude, position.latitude),
      );

      _userPosition = userPoint;

      if (_userMarker == null) {
        _userMarker = await _userAnnotationManager?.create(
          PointAnnotationOptions(
            geometry: userPoint,
            image: _rotatedUserIcon ?? _userIconData!,
            iconSize: 1.5,
          ),
        );
      } else {
        final updatedMarker = PointAnnotation(
          id: _userMarker!.id,
          geometry: userPoint,
          image: _rotatedUserIcon ?? _userIconData!,
          iconSize: 1.5,
        );
        await _userAnnotationManager?.update(updatedMarker);
        _userMarker = updatedMarker; // Actualiza referencia
      }
    });
  }

  Future<void> _drawLineaGeometry() async {
    final geometria = widget.linea.geometriaCompleta;
    if (geometria?.coordinates == null || geometria!.coordinates!.isEmpty)
      return;

    // Dibujar la línea principal
    await _polylineAnnotationManager?.create(
      PolylineAnnotationOptions(
        geometry: LineString(
          coordinates:
              geometria.coordinates!
                  .map((coord) => Position(coord[0], coord[1]))
                  .toList(),
        ),
        lineColor: 0xFF093490,
        lineWidth: 6.0,
        lineJoin: LineJoin.ROUND,
        lineOpacity: 0.8,
      ),
    );

    // Dibujar punto de inicio (primer coordenada)
    if (geometria.coordinates!.isNotEmpty) {
      final firstCoord = geometria.coordinates!.first;
      await _circleAnnotationManager?.create(
        CircleAnnotationOptions(
          geometry: Point(coordinates: Position(firstCoord[0], firstCoord[1])),
          circleRadius: 8.0,
          circleColor: 0xFF12B590, // Verde
          circleStrokeWidth: 2.0,
          circleStrokeColor: 0xFF0D8E72,
        ),
      );
    }

    // Dibujar punto final (última coordenada)
    if (geometria.coordinates!.length > 1) {
      final lastCoord = geometria.coordinates!.last;
      await _circleAnnotationManager?.create(
        CircleAnnotationOptions(
          geometry: Point(coordinates: Position(lastCoord[0], lastCoord[1])),
          circleRadius: 8.0,
          circleColor: 0xFFB51212, // Rojo
          circleStrokeWidth: 2.0,
          circleStrokeColor: 0xFF8E0D0D,
        ),
      );
    }
  }

  void _onPositionUpdate(geo.Position position) {
    // Cancelar cualquier envío pendiente
    _debounceTimer?.cancel();

    // Programar envío para dentro de 2 segundos
    _debounceTimer = Timer(Duration(seconds: 10), () async {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) return;

      await guardarUbicacion(
        conductorId: user.id,
        latitud: position.latitude,
        longitud: position.longitude,
      );

      print('Ubicación enviada: ${position.latitude}, ${position.longitude}');
    });
  }

  int _getLineColor(String? codigoLinea) {
    // Asignar colores basados en el código de línea
    switch (codigoLinea?.substring(0, 1)) {
      case 'A':
        return 0xFF4287F5; // Azul
      case 'B':
        return 0xFFB512B5; // Morado
      case 'C':
        return 0xFF12B590; // Verde
      default:
        return 0xFFF5A742; // Naranja
    }
  }

  void _showLineaInfo() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Detalles de la Ruta",
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text('Linea 88'),
              const SizedBox(height: 8),
              Text(
                'Distancia: ${((25094 ?? 0) / 10000).toStringAsFixed(2)} km',
              ),

              const SizedBox(height: 8),
              Text(
                'Duración: ${((66006 ?? 0) / 1000).toStringAsFixed(2)} min',
              ),

              const SizedBox(height: 8),
              Text('Puntos: ${widget.linea.numeroPoints ?? 'N/A'}'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }
}
