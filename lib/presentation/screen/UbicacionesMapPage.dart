/* class MapaConductoresPage extends StatefulWidget {
  final LineaIdEntity linea;

  const MapaConductoresPage({super.key, required this.linea});

  @override
  State<MapaConductoresPage> createState() => _MapaConductoresPageState();
}

class _MapaConductoresPageState extends State<MapaConductoresPage> {

} */

// presentation/pages/linea_id_map_page.dart

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:app_transporte/data/datasources/guardarUbicacion.dart';
import 'package:app_transporte/data/datasources/obtenerUbicaciones.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/entities/linea_id_entity.dart';
import 'dart:async';
import 'package:geolocator/geolocator.dart' as geo;

class MapaConductoresPage extends StatefulWidget {
  final LineaIdEntity linea;

  const MapaConductoresPage({super.key, required this.linea});

  @override
  State<MapaConductoresPage> createState() => _MapaConductoresPageState();
}

class _MapaConductoresPageState extends State<MapaConductoresPage> {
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
  Map<String, PointAnnotation> _conductoresMarkers = {};
  final UbicacionService _ubicacionService = UbicacionService();
  PointAnnotationManager? _conductoresAnnotationManager;

  Uint8List? _conductorIconData;

  Future<void> _loadConductorIcon() async {
    final ByteData byteData = await rootBundle.load(
      'assets/icon_conductor.png',
    );
    _conductorIconData = byteData.buffer.asUint8List();
  }

  @override
  void initState() {
    super.initState();
    _loadUserIcon();
    _loadConductorIcon(); // <-- aquí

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
    if (_userIconData == null) return;

    final rotatedIcon = await rotateAndChangeColor(
      _userIconData!,
      _heading ?? 0,
      const Color(0xFFFFFFFF),
    );

    _rotatedUserIcon = rotatedIcon;

    if (_userMarker != null &&
        _userAnnotationManager != null &&
        _userPosition != null) {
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

    paint.colorFilter = ColorFilter.mode(color, BlendMode.srcATop);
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
      'assets/location-start.png',
    );
    _userIconData = byteData.buffer.asUint8List();
    _rotatedUserIcon = _userIconData; // Inicialmente sin rotar
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Ruta de Linea"), actions: [
          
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
          _conductoresAnnotationManager =
              await mapboxMap!.annotations.createPointAnnotationManager();

          // Aquí llamas a iniciar la carga y suscripción de ubicaciones
          await _iniciarSuscripcionUbicaciones();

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
              Text('Linea 58'),
              const SizedBox(height: 8),
              Text(
                'Distancia: ${((widget.linea.distanciaTotal ?? 0) / 10000).toStringAsFixed(2)} km',
              ),

              const SizedBox(height: 8),
              Text(
                'Duración: ${((widget.linea.duracionTotal ?? 0) / 1000).toStringAsFixed(2)} min',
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

  Future<void> _iniciarSuscripcionUbicaciones() async {
    final ubicaciones = await _ubicacionService.obtenerUbicaciones();

    for (final item in ubicaciones) {
      final id = item['id'].toString();
      final lat = item['latitud'] as double;
      final lon = item['longitud'] as double;

      final point = Point(coordinates: Position(lon, lat));

      final marker = await _conductoresAnnotationManager?.create(
        PointAnnotationOptions(
          geometry: point,
          image: _conductorIconData, // usa el nuevo icono
          iconSize: 0.9,
        ),
      );

      if (marker != null) _conductoresMarkers[id] = marker;
    }

    _ubicacionService.suscribirseUbicaciones((payload) async {
      // El payload tiene la info de cambio, lo debes adaptar:
      final newRecord = payload['new'] ?? {};
      final oldRecord = payload['old'] ?? {};
      final id = newRecord['id']?.toString() ?? oldRecord['id']?.toString();
      final direccion = (newRecord['direccion'] ?? 0).toDouble();
      final rotatedIcon = await rotateAndChangeColor(
        _conductorIconData!,
        direccion,
        const Color(0xFFFFFFFF),
      );

      if (id == null) return;

      if (payload['eventType'] == 'INSERT' ||
          payload['eventType'] == 'UPDATE') {
        final lat = newRecord['latitud'] as double;
        final lon = newRecord['longitud'] as double;
        final direccion = (newRecord['direccion'] ?? 0).toDouble();
        final point = Point(coordinates: Position(lon, lat));

        if (_conductoresMarkers.containsKey(id)) {
          final updated = PointAnnotation(
            id: id,
            geometry: point,
            image: rotatedIcon,
            iconSize: 1.2,
          );
          await _conductoresAnnotationManager?.update(updated);
          _conductoresMarkers[id] = updated;
        } else {
          final marker = await _userAnnotationManager?.create(
            PointAnnotationOptions(geometry: point, iconSize: 1.2),
          );
          if (marker != null) _conductoresMarkers[id] = marker;
        }
      } else if (payload['eventType'] == 'DELETE') {
        if (_conductoresMarkers.containsKey(id)) {
          await _userAnnotationManager?.delete(_conductoresMarkers[id]!);
          _conductoresMarkers.remove(id);
        }
      }
    });
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _ubicacionService.cancelarSuscripcion();
    super.dispose();
  }
}
