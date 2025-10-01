/* import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:app_transporte/domain/entities/linea_id_entity.dart';

class LineaAnnotations {
  final LineaIdEntity linea;
  MapboxMap? _mapboxMap;
  PolylineAnnotationManager? _polylineManager;
  CircleAnnotationManager? _circleManager;

  LineaAnnotations({required this.linea});

  void setMap(MapboxMap mapboxMap) => _mapboxMap = mapboxMap;

  Future<void> initialize() async {
    if (_mapboxMap == null) return;
    
    _polylineManager = await _mapboxMap!.annotations.createPolylineAnnotationManager();
    _circleManager = await _mapboxMap!.annotations.createCircleAnnotationManager();
    
    await _drawLineaGeometry();
  }

  Future<void> _drawLineaGeometry() async {
    final geometria = linea.geometriaCompleta;
    if (geometria?.coordinates == null || geometria!.coordinates!.isEmpty) return;

    await _drawMainLine(geometria);
    await _drawStartAndEndPoints(geometria);
  }

  Future<void> _drawMainLine(Geometria geometria) async {
    await _polylineManager?.create(
      PolylineAnnotationOptions(
        geometry: LineString(
          coordinates: geometria.coordinates!
              .map((coord) => Position(coord[0], coord[1]))
              .toList(),
        ),
        lineColor: _getLineColor(linea.lineaCodigo),
        lineWidth: 6.0,
        lineJoin: LineJoin.ROUND,
        lineOpacity: 0.8,
      ),
    );
  }

  Future<void> _drawStartAndEndPoints(Geometria geometria) async {
    if (geometria.coordinates!.isNotEmpty) {
      await _drawPoint(geometria.coordinates!.first, 0xFF12B590);
    }
    if (geometria.coordinates!.length > 1) {
      await _drawPoint(geometria.coordinates!.last, 0xFFB51212);
    }
  }

  Future<void> _drawPoint(List<double> coord, int color) async {
    await _circleManager?.create(
      CircleAnnotationOptions(
        geometry: Point(coordinates: Position(coord[0], coord[1])),
        circleRadius: 8.0,
        circleColor: color,
        circleStrokeWidth: 2.0,
        circleStrokeColor: color - 0x00200000,
      ),
    );
  }

  int _getLineColor(String? codigoLinea) {
    switch (codigoLinea?.substring(0, 1)) {
      case 'A': return 0xFF4287F5;
      case 'B': return 0xFFB512B5;
      case 'C': return 0xFF12B590;
      default: return 0xFFF5A742;
    }
  }
} */