
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:app_transporte/features/func_principal/domain/entities/linea_id_entity.dart';

class LineaAnnotations {
  final LineaIdEntity linea;
  MapboxMap? _mapboxMap;
  PolylineAnnotationManager? _polylineManager;
  CircleAnnotationManager? _circleManager;
  PointAnnotationManager? _pointManager;

  LineaAnnotations({required this.linea, MapboxMap? mapboxMap}):_mapboxMap=mapboxMap;

  /// Establece el mapa de Mapbox
  void setMap(MapboxMap mapboxMap) => _mapboxMap = mapboxMap;

  /// Inicializa los managers y dibuja la geometría
  Future<void> initialize() async {
    if (_mapboxMap == null) return;
    
    _polylineManager = await _mapboxMap!.annotations.createPolylineAnnotationManager();
    _circleManager = await _mapboxMap!.annotations.createCircleAnnotationManager();
    _pointManager = await _mapboxMap!.annotations.createPointAnnotationManager();
    
    await _drawLineaGeometry();
  }

  /// Dibuja toda la geometría de la línea
  Future<void> _drawLineaGeometry() async {
    final geometria = linea.geometriaCompleta;
    if (geometria?.coordinates == null || geometria!.coordinates!.isEmpty) return;

    await _drawMainLine(geometria);
    await _drawStartAndEndPoints(geometria);
  }

  /// Dibuja la línea principal de la ruta
  Future<void> _drawMainLine(GeometriaCompletaEntity geometria) async {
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

  /// Dibuja los puntos de inicio y fin de la ruta
  Future<void> _drawStartAndEndPoints(GeometriaCompletaEntity geometria) async {
    if (geometria.coordinates!.isNotEmpty) {
      await _drawPoint(geometria.coordinates!.first, 0xFF12B590);
    }
    if (geometria.coordinates!.length > 1) {
      await _drawPoint(geometria.coordinates!.last, 0xFFB51212);
    }
  }

  /// Dibuja un punto en el mapa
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

  /// Obtiene el color de la línea basado en su código
  int _getLineColor(String? codigoLinea) {
    switch (codigoLinea?.substring(0, 1)) {
      case 'A': return 0xFF4287F5;
      case 'B': return 0xFFB512B5;
      case 'C': return 0xFF12B590;
      default: return 0xFFF5A742;
    }
  }

  /// Manager de anotaciones de puntos (para conductores)
  PointAnnotationManager? get pointManager => _pointManager;

  /// Limpieza de recursos
  Future<void> dispose() async {
    // Opcional: Limpiar anotaciones si es necesario
    await _polylineManager?.deleteAll();
    await _circleManager?.deleteAll();
    await _pointManager?.deleteAll();
  }
}