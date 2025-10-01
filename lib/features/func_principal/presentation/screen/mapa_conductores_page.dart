import 'dart:convert';
import 'dart:typed_data';
import 'package:app_transporte/features/func_principal/domain/entities/conductor.dart';
import 'package:app_transporte/features/obtener_ruta_optima/domain/entities/ruta_entity.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:app_transporte/features/func_principal/domain/entities/linea_id_entity.dart';

import 'package:app_transporte/features/func_principal/presentation/bloc/obtener_ub_conductores/obtener_ub_conductores_bloc.dart';

import 'package:http/http.dart' as http;

class MapaConductoresPage extends StatefulWidget {
  final LineaIdEntity linea;

  const MapaConductoresPage({super.key, required this.linea});

  @override
  State<MapaConductoresPage> createState() => _MapaConductoresPageState();
}

class _MapaConductoresPageState extends State<MapaConductoresPage> {
  MapboxMap? mapboxMap;

  Uint8List? conductorIcon;
  Uint8List? userIcon;
  Uint8List? markerIcon;
  List<Point> tappedPoints = [];
  double? _rutaDuracion; // en minutos
   String MAPBOX_ACCESS_TOKEN = String.fromEnvironment('ACCESS_TOKEN');
  PointAnnotationManager? pointAnnotationManager; // para conductores
  PointAnnotationManager?
  startEndAnnotationManager; // para inicio/fin de la línea
  PointAnnotationManager? tapAnnotationManager; // para taps del usuario

  bool _rutaVisible = false; // 👈 indicador de ruta

  // Map to relate annotation id to Ubicacion
  final Map<String, Ubicacion> _annotationUbicacionMap = {};

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
    _loadIcons();
    context.read<UbicacionesBloc>().add(IniciarListaUbicacionConductores());
    _loadMarkerIcon();
  }

  Future<void> _loadMarkerIcon() async {
    final bytes = await rootBundle.load('assets/location-start.png');
    setState(() {
      markerIcon = bytes.buffer.asUint8List();
    });
  }

  Future<void> _requestLocationPermission() async {
    await geo.Geolocator.requestPermission();
  }

  Future<void> _loadIcons() async {
    final conductorBytes = await rootBundle.load('assets/icon_conductor.png');
    final userBytes = await rootBundle.load('assets/location-start.png');
    setState(() {
      conductorIcon = conductorBytes.buffer.asUint8List();
      userIcon = userBytes.buffer.asUint8List();
    });
  }

  void _onMapCreated(MapboxMap mapboxMap) async {
    this.mapboxMap = mapboxMap;

    await mapboxMap.location.updateSettings(
      LocationComponentSettings(
        enabled: true,
        pulsingEnabled: true,
        showAccuracyRing: true,
      ),
    );

    // Draw route line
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

    pointAnnotationManager =
        await mapboxMap.annotations.createPointAnnotationManager();

    if (widget.linea.geometriaCompleta?.coordinates?.isNotEmpty == true) {
      final coords = widget.linea.geometriaCompleta!.coordinates!;
      await _addStartEndMarkers(
        startLng: coords.first[0],
        startLat: coords.first[1],
        endLng: coords.last[0],
        endLat: coords.last[1],
      );
    }

    pointAnnotationManager!.addOnPointAnnotationClickListener(
      MyPointAnnotationClickListener(
        context: context,
        annotationMap: _annotationUbicacionMap,
        showConductorInfo: _showConductorInfo,
      ),
    );

    // Manager para inicio/fin de la línea
    startEndAnnotationManager =
        await mapboxMap.annotations.createPointAnnotationManager();

    // Manager para taps
    tapAnnotationManager =
        await mapboxMap.annotations.createPointAnnotationManager();
  }

  Future<void> _addStartEndMarkers({
    required double startLng,
    required double startLat,
    required double endLng,
    required double endLat,
  }) async {
    if (pointAnnotationManager == null) return;

    // Load the start and end icons
    final startBytes = await rootBundle.load('assets/location-start.png');
    final endBytes = await rootBundle.load('assets/location-end.png');
    final startIcon = startBytes.buffer.asUint8List();
    final endIcon = endBytes.buffer.asUint8List();

    // Create PointAnnotationOptions for start and end
    final startOption = PointAnnotationOptions(
      geometry: Point(coordinates: Position(startLng, startLat)),
      image: startIcon,
      iconSize: 1.0,
    );
    final endOption = PointAnnotationOptions(
      geometry: Point(coordinates: Position(endLng, endLat)),
      image: endIcon,
      iconSize: 1.0,
    );
    if (startEndAnnotationManager == null) return;
    // Add the annotations to the map
    await pointAnnotationManager!.createMulti([startOption, endOption]);
  }

  Future<void> _mostrarMarcadores(List<Ubicacion> ubicaciones) async {
    if (pointAnnotationManager == null ||
        conductorIcon == null ||
        userIcon == null)
      return;
    await pointAnnotationManager!.deleteAll();
    _annotationUbicacionMap.clear();

    final options =
        ubicaciones.map((u) {
          final esConductor = u.conductor.idConductor.isNotEmpty;
          return PointAnnotationOptions(
            geometry: Point(coordinates: Position(u.longitud, u.latitud)),
            image: esConductor ? conductorIcon : userIcon,
            iconSize: 0.9,
          );
        }).toList();

    final annotations = await pointAnnotationManager!.createMulti(options);

    // Relate annotation id to Ubicacion
    for (int i = 0; i < annotations.length; i++) {
      _annotationUbicacionMap[annotations[i]!.id] = ubicaciones[i];
    }
  }

  void _showConductorInfo(BuildContext context, Conductor conductor) {
    showModalBottomSheet(
      context: context,
      builder:
          (_) => Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Conductor: ${conductor.nombreConductor}',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('Vehículo: ${conductor.modelovehiculo}'),
                Text('Matrícula: ${conductor.matricula}'),
                Text('Color: ${conductor.colorVhiculo}'),
              ],
            ),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text('Conductores'),
          actions: [
            IconButton(
              onPressed: () {
                _mostrarInfoLinea(context, widget.linea);
              },
              icon: Icon(Icons.info),
            ),
          ],
        ),
        body: Stack(
          children: [
            BlocListener<UbicacionesBloc, UbicacionesState>(
              listener: (context, state) {
                if (state is UbicacionesLoaded) {
                  _mostrarMarcadores(state.ubicacion);
                  context.read<UbicacionesBloc>().add(EscucharUbicaciones());
                }
                if (state is OverRutaLoaded) {
                  _dibujarRuta(state.ruta);
                }
              },
              child: MapWidget(
                key: ValueKey("mapWidget"),
                styleUri: MapboxStyles.MAPBOX_STREETS,
                cameraOptions: CameraOptions(
                  center:
                      widget.linea.geometriaCompleta?.coordinates?.isNotEmpty ==
                              true
                          ? Point(
                            coordinates: Position(
                              widget
                                  .linea
                                  .geometriaCompleta!
                                  .coordinates!
                                  .first[0],
                              widget
                                  .linea
                                  .geometriaCompleta!
                                  .coordinates!
                                  .first[1],
                            ),
                          )
                          : null,
                  zoom: 14.0,
                ),
                onMapCreated: _onMapCreated,
                onTapListener: _onMapTap,
              ),
            ),

            // 👇 Card visible solo cuando hay ruta
            if (_rutaVisible)
              Positioned(
                top: 16,
                left: 16,
                child: Card(
                  color: Colors.white,
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Text(
                          "Ruta en curso 🚍",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.blueAccent,
                          ),
                        ),
                        Text('tiempo estimado: $_rutaDuracion min'),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),

        bottomSheet: Container(
          child: ElevatedButton(
            onPressed: () {
              if (tappedPoints.length == 2) {
                final start = tappedPoints[0].coordinates;
                final end = tappedPoints[1].coordinates;
                print('Start: ${start.lng}, ${start.lat}');
                print('End: ${end.lng}, ${end.lat}');
                // Aquí puedes llamar a tu función para calcular la ruta óptima
                context.read<UbicacionesBloc>().add(
                  FetchRuta(
                    id: widget.linea.matchingId ?? 0,
                    start: [start.lng.toDouble(), start.lat.toDouble()],
                    end: [end.lng.toDouble(), end.lat.toDouble()],
                  ),
                );
              } else {
                print(
                  'Por favor, selecciona exactamente dos puntos en el mapa.',
                );
              }
            },
            child: Text('Calcular'),
          ),
        ),
      ),
    );
  }

  void _dibujarRuta(Ruta ruta) async {
    if (mapboxMap == null) return;

    final geojson = {
      "type": "FeatureCollection",
      "features": [
        {
          "type": "Feature",
          "geometry": {"type": "LineString", "coordinates": ruta.coordinates},
          "properties": {},
        },
      ],
    };

    final duracionSegundos = await calcularDuracion(ruta.coordinates);

    if (duracionSegundos != null) {
      final duracionMinutos = (duracionSegundos / 60).round();
      print('Duración estimada: $duracionMinutos minutos');
      // Aquí puedes mostrarlo en el Card que superpones al mapa
      setState(() {
        _rutaDuracion = duracionMinutos.toDouble();
        _rutaVisible = true;
      });
    }

    final geojsonString = json.encode(geojson);

    final hasSource = await mapboxMap!.style.styleSourceExists("opt_route");

    if (hasSource) {
      await mapboxMap!.style.setStyleSourceProperty(
        "opt_route",
        "data",
        geojsonString,
      );
    } else {
      await mapboxMap!.style.addSource(
        GeoJsonSource(id: "opt_route", data: geojsonString),
      );

      await mapboxMap!.style.addLayer(
        LineLayer(
          id: "opt_route_layer",
          sourceId: "opt_route",
          lineColor: Colors.blue.value,
          lineWidth: 4.0,
        ),
      );
    }

    setState(() {
      _rutaVisible = true; // 👈 mostrar el card
    });
  }

  void _onMapTap(MapContentGestureContext context) async {
    if (tapAnnotationManager == null || markerIcon == null) return;

    tappedPoints.add(context.point);

    if (tappedPoints.length > 2) {
      tappedPoints.removeAt(0);
    }

    // Solo borro taps anteriores (no afecta conductores ni inicio/fin)
    await tapAnnotationManager!.deleteAll();

    for (final point in tappedPoints) {
      await tapAnnotationManager!.create(
        PointAnnotationOptions(
          geometry: point,
          image: markerIcon,
          iconSize: 1.0,
        ),
      );
    }
  }

  Future<double?> calcularDuracion(List<List<double>> coordinates) async {
    if (coordinates.isEmpty) return null;

    final start = coordinates.first;
    final end = coordinates.last;
    print(MAPBOX_ACCESS_TOKEN );
    final url =
        'https://api.mapbox.com/directions/v5/mapbox/driving/${start[0]},${start[1]};${end[0]},${end[1]}?access_token=pk.eyJ1Ijoiam9zZTc2NyIsImEiOiJjbWc3Y29xeXUwcWM5MmpweGhpN2ZweTFxIn0.nwHgvODNUrQy3q6uDH7veA';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['routes'] != null && data['routes'].isNotEmpty) {
        final duration = data['routes'][0]['duration']; // en segundos
        print('Duración estimada: $duration segundos');
        return duration.toDouble();
      }
    } else {
      print('Error al obtener duración: ${response.statusCode}');
    }
    return null;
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
}

class MyPointAnnotationClickListener implements OnPointAnnotationClickListener {
  final BuildContext context;
  final Map<String, Ubicacion> annotationMap;
  final void Function(BuildContext, Conductor) showConductorInfo;

  MyPointAnnotationClickListener({
    required this.context,
    required this.annotationMap,
    required this.showConductorInfo,
  });

  @override
  bool onPointAnnotationClick(PointAnnotation annotation) {
    final ubicacion = annotationMap[annotation.id];
    if (ubicacion != null) {
      showConductorInfo(context, ubicacion.conductor);
      return true;
    }
    return false;
  }
}
