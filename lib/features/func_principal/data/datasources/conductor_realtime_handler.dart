import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ConductorRealtimeHandler {
  MapboxMap? _mapboxMap;
  PointAnnotationManager? _pointManager;
  PointAnnotation? _conductorMarker;
  Uint8List? _conductorIconData;
  StreamSubscription? _subscription;
  String? _currentUserId;
  RealtimeChannel? _realtimeChannel;

  void setMap(MapboxMap mapboxMap) {
    _mapboxMap = mapboxMap;
    if (_mapboxMap != null) {
      initialize();
    }
  }

  Future<void> initialize() async {
    if (_mapboxMap == null) return;

    try {
      await _loadConductorIcon();
      _pointManager = await _mapboxMap!.annotations.createPointAnnotationManager();
      _currentUserId = Supabase.instance.client.auth.currentUser?.id;
      _startRealtimeListener();
    } catch (e) {
      throw Exception('Error initializing ConductorRealtimeHandler: $e');
    }
  }

  Future<void> _loadConductorIcon() async {
    try {
      final ByteData byteData = await rootBundle.load('assets/icon_conductor.png');
      _conductorIconData = byteData.buffer.asUint8List();
    } catch (e) {
      throw Exception('Error loading conductor icon: $e');
    }
  }

  void _startRealtimeListener() {
    if (_currentUserId == null) return;

    // Opción 1: Usando stream() para consultas periódicas
    _subscription = Supabase.instance.client
        .from('ubicaciones')
        .stream(primaryKey: ['id'])
        .eq('conductor_id', _currentUserId!)
        .order('utlima_actualizacion', ascending: false)
        .limit(1)
        .listen((List<Map> locations) {
          if (locations.isNotEmpty) {
            _updateConductorMarker(locations.first);
          }
        });

  }

  Future<void> _updateConductorMarker(dynamic locationData) async {
    if (_pointManager == null) return;

    try {
      final lat = locationData['latitude'] as double;
      final lng = locationData['longitude'] as double;
      final point = Point(coordinates: Position(lng, lat));

      if (_conductorMarker == null) {
        _conductorMarker = await _pointManager!.create(
          PointAnnotationOptions(
            geometry: point,
            image: _conductorIconData,
            iconSize: 1.5,
            iconAnchor: IconAnchor.BOTTOM,
          ),
        );
      } else {
        final updatedMarker = PointAnnotation(
          id: _conductorMarker!.id,
          geometry: point,
          image: _conductorIconData,
          iconSize: 1.5,
        );
        await _pointManager!.update(updatedMarker);
        _conductorMarker = updatedMarker;
      }
    } catch (e) {
      print('Error actualizando marcador: $e');
    }
  }

  void dispose() {
    _subscription?.cancel();
    _realtimeChannel?.unsubscribe();
    _pointManager = null;
    _conductorMarker = null;
  }
}