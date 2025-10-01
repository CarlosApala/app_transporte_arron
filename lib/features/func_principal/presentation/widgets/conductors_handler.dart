import 'dart:typed_data';
import 'package:app_transporte/features/func_principal/domain/entities/conductor.dart';
import 'package:flutter/services.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

class ConductorsHandler {
  MapboxMap? _mapboxMap;
  PointAnnotationManager? _pointManager;
  final Map<String, PointAnnotation> _markers = {};
  Uint8List? _conductorIcon;
  bool _isInitialized = false;

  void setMap(MapboxMap mapboxMap) {
    _mapboxMap = mapboxMap;
  }

  Future<void> initialize() async {
    if (_mapboxMap == null || _isInitialized) return;

    try {
      _pointManager = await _mapboxMap!.annotations.createPointAnnotationManager();
      await _loadConductorIcon();
      _isInitialized = true;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _loadConductorIcon() async {
    final byteData = await rootBundle.load('assets/icon_conductor.png');
    _conductorIcon = byteData.buffer.asUint8List();
  }

  /// Actualiza los marcadores con la lista completa de ubicaciones
  Future<void> updateMarkers(List<Ubicacion> ubicaciones) async {
    if (_pointManager == null) return;

    final nuevosIds = ubicaciones.map((e) => e.conductor.idConductor.toString()).toSet();

    // Eliminar marcadores que ya no están
    for (final id in _markers.keys.toList()) {
      if (!nuevosIds.contains(id)) {
        await _pointManager!.delete(_markers[id]!);
        _markers.remove(id);
      }
    }

    // Crear o actualizar marcadores nuevos
    for (final ubicacion in ubicaciones) {
      final id = ubicacion.conductor.idConductor.toString();
      final position = Point(coordinates: Position(ubicacion.longitud, ubicacion.latitud));

      if (_markers.containsKey(id)) {
        // No existe copyWith en PointAnnotation, eliminar y crear nuevo para actualizar
        await _pointManager!.delete(_markers[id]!);
        _markers.remove(id);
      }

      final marker = await _pointManager!.create(
        PointAnnotationOptions(
          geometry: position,
          image: _conductorIcon,
          iconSize: 0.9,
        ),
      );
      if (marker != null) {
        _markers[id] = marker;
      }
    }
  }

  void dispose() {
    _markers.clear();
    _isInitialized = false;
  }
}
