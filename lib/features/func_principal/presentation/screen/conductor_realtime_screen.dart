import 'dart:async';
import 'dart:convert';
import 'package:app_transporte/features/func_principal/domain/entities/conductor.dart';
import 'package:app_transporte/features/func_principal/domain/entities/linea_id_entity.dart';
import 'package:app_transporte/features/func_principal/presentation/bloc/enviar_ubi_conductores/enviar_ubi_conductores_bloc.dart';

import 'package:app_transporte/features/func_principal/presentation/bloc/obtener_ub_conductores/obtener_ub_conductores_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:app_transporte/features/func_principal/presentation/widgets/linea_annotations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ConductorRealtimeScreen extends StatefulWidget {
  final LineaIdEntity linea;

  const ConductorRealtimeScreen({super.key, required this.linea});

  @override
  State<ConductorRealtimeScreen> createState() =>
      _ConductorRealtimeScreenState();
}

class _ConductorRealtimeScreenState extends State<ConductorRealtimeScreen> {
  MapboxMap? mapboxMap;
  CircleAnnotationManager? circleAnnotationManager;
  PointAnnotationManager? userAnnotationManager;
  PointAnnotation? userAnnotation;
  Uint8List? userIcon;
  // Inside your _ConductorRealtimeScreenState class:
  Timer? _locationTimer;
  StreamSubscription<geo.Position>? _positionStream;
  @override
  void initState() {
    super.initState();
    // Solicita ubicaciones al iniciar
    //context.read<UbicacionesBloc>().add(IniciarListaUbicacionConductores());
    _loadUserIcon();
    _startSendingLocation();
    _startLocationUpdates();
  }

  void _startLocationUpdates() async {
    await geo.Geolocator.requestPermission();
    _positionStream = geo.Geolocator.getPositionStream(
      locationSettings: geo.LocationSettings(
        accuracy: geo.LocationAccuracy.high,
        distanceFilter: 1,
      ),
    ).listen((position) async {
      if (mapboxMap == null ||
          userIcon == null ||
          userAnnotationManager == null)
        return;

      final userPoint = Point(
        coordinates: Position(position.longitude, position.latitude),
      );

      // If the annotation already exists, update its position
      if (userAnnotation != null) {
        await userAnnotationManager!.delete(userAnnotation!);
      }
      userAnnotation = await userAnnotationManager!.create(
        PointAnnotationOptions(
          geometry: userPoint,
          image: userIcon,
          iconSize: 1.0,
        ),
      );
    });
  }

  Future<void> _loadUserIcon() async {
    final bytes = await rootBundle.load('assets/icon_conductor.png');
    setState(() {
      userIcon = bytes.buffer.asUint8List();
    });
  }

  void _startSendingLocation() async {
    final permission = await geo.Geolocator.checkPermission();
    if (permission == geo.LocationPermission.denied) {
      final request = await geo.Geolocator.requestPermission();
      if (request == geo.LocationPermission.denied ||
          request == geo.LocationPermission.deniedForever) {
        print("Permisos de ubicación denegados.");
        return;
      }
    }

    _locationTimer = Timer.periodic(Duration(seconds: 3), (timer) async {
      try {
        final position = await geo.Geolocator.getCurrentPosition(
          desiredAccuracy: geo.LocationAccuracy.high,
        );
        print(
          "Enviando ubicación: ${position.latitude}, ${position.longitude}",
        );
        context.read<UbicacionConductoresBloc>().add(
          EnviarUbicacionEvent(
            latitud: position.latitude,
            longitud: position.longitude,
          ),
        );
      } catch (e) {
        print("Error obteniendo ubicación: $e");
      }
    });
  }

  void _onMapCreated(MapboxMap mapboxMap) async {
    this.mapboxMap = mapboxMap;

    // Mostrar la ubicación del usuario
    await mapboxMap.location.updateSettings(
      LocationComponentSettings(
        enabled: false,
        pulsingEnabled: true,
        showAccuracyRing: true,
      ),
    );

    // Dibujar la línea de la ruta
    final coordinates =
        widget.linea.geometriaCompleta?.coordinates
            ?.map((coord) => Position(coord[0], coord[1]))
            .toList();

    if (coordinates != null && coordinates.isNotEmpty) {
      final geojson = {
        "type": "FeatureCollection",
        "features": [
          {
            "type": "Feature",
            "geometry": {
              "type": "LineString",
              "coordinates": widget.linea.geometriaCompleta!.coordinates,
            },
          },
        ],
      };
      final geojsonString = json.encode(geojson);
      await mapboxMap.style.addSource(
        GeoJsonSource(id: "route", data: geojsonString),
      );

      await mapboxMap.style.addLayer(
        LineLayer(
          id: "route_layer",
          sourceId: "route",
          lineColor: Colors.red.value,
          lineWidth: 5.0,
        ),
      );
    }

    // Crea el manager de anotaciones para los conductores
    /* circleAnnotationManager =
        await mapboxMap.annotations.createCircleAnnotationManager(); */
    userAnnotationManager =
        await mapboxMap.annotations.createPointAnnotationManager();
  }

  // Función para mostrar los marcadores de los conductores
  Future<void> _mostrarConductores(List<Ubicacion> ubicaciones) async {
    if (circleAnnotationManager == null) return;
    await circleAnnotationManager!.deleteAll();

    final options =
        ubicaciones
            .map(
              (u) => CircleAnnotationOptions(
                geometry: Point(coordinates: Position(u.longitud, u.latitud)),
                circleColor: Colors.blue.value,
                circleRadius: 10.0,
                isDraggable: false,
              ),
            )
            .toList();

    await circleAnnotationManager!.createMulti(options);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Ubicacion de los conductores"),
        actions: [
          IconButton(
            onPressed: () {
              _mostrarInfoLinea(context, widget.linea);
            },
            icon: Icon(Icons.info),
          ),
          IconButton(
            onPressed: () async {
              final confirmed = await _confirmLogout(context);
              if (confirmed) {
                await Supabase.instance.client.auth.signOut();
                // Por ejemplo, navega a la pantalla de login y elimina el historial
                Navigator.of(
                  context,
                ).pushNamedAndRemoveUntil('/login', (route) => false);
              }
            },
            icon: Icon(Icons.exit_to_app),
          ),
        ],
      ),
      body: BlocListener<UbicacionesBloc, UbicacionesState>(
        listener: (context, state) {
          if (state is UbicacionesLoaded) {
            _mostrarConductores(state.ubicacion);
          }
        },
        child: MapWidget(
          key: ValueKey("mapWidget"),
          styleUri: MapboxStyles.MAPBOX_STREETS,
          cameraOptions: CameraOptions(
            center:
                widget.linea.geometriaCompleta?.coordinates?.isNotEmpty == true
                    ? Point(
                      coordinates: Position(
                        widget.linea.geometriaCompleta!.coordinates!.first[0],
                        widget.linea.geometriaCompleta!.coordinates!.first[1],
                      ),
                    )
                    : null,
            zoom: 14.0,
          ),
          onMapCreated: _onMapCreated,
        ),
      ),
    );
  }

  Future<bool> _confirmLogout(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: const Text('Confirmar'),
                content: const Text('¿Quieres cerrar sesión?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: const Text('Cancelar'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    child: const Text('Cerrar sesión'),
                  ),
                ],
              ),
        ) ??
        false; // Si el usuario cierra el diálogo sin elegir, devuelve false
  }

  void _mostrarInfoLinea(BuildContext context, LineaIdEntity linea) {
    showModalBottomSheet(
      context: context,
      builder:
          (_) => Padding(
            padding: const EdgeInsets.all(16.0),
            child: Wrap(
              children: [
                _buildInfoTile('Linea', '88'),
                _buildInfoTile(
                  'Distancia Total',
                  '${linea.distanciaTotal ?? 14.56} km',
                ),
                _buildInfoTile('Duración Total', '1h 36 minutos'),
              ],
            ),
          ),
    );
  }

  Widget _buildInfoTile(String title, String? subtitle) {
    return ListTile(
      title: Text(title),
      subtitle: Text(subtitle ?? 'No disponible'),
    );
  }

  @override
  void dispose() {
    _locationTimer?.cancel();
    _positionStream?.cancel();
    super.dispose();
  }
}
