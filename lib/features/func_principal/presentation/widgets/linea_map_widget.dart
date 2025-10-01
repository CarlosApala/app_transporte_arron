import 'package:app_transporte/features/func_principal/presentation/widgets/linea_annotations.dart';
import 'package:app_transporte/features/func_principal/presentation/widgets/user_location_handler.dart';
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:app_transporte/features/func_principal/domain/entities/linea_id_entity.dart';
import 'package:geolocator/geolocator.dart' as geo;

class LineaMapWidget extends StatefulWidget {
  final LineaIdEntity line;

  const LineaMapWidget({super.key, required this.line});

  @override
  State<LineaMapWidget> createState() => _LineaMapWidgetState();
}

class _LineaMapWidgetState extends State<LineaMapWidget> {
  MapboxMap? mapboxMap;
  late final LineaAnnotations _lineAnnotations;
  late final UserLocationHandler _userLocationHandler;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _lineAnnotations = LineaAnnotations(linea: widget.line);
    _userLocationHandler = UserLocationHandler();
  }

  @override
  Widget build(BuildContext context) {
    if (_errorMessage != null) {
      return Center(child: Text(_errorMessage!));
    }
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final firstPoint = widget.line.geometriaCompleta?.coordinates?.firstOrNull;
    
    return MapWidget(
      key: const ValueKey("lineMapWidget"),
      styleUri: "mapbox://styles/mapbox/streets-v12",
      cameraOptions: CameraOptions(
        center: firstPoint != null
            ? Point(coordinates: Position(firstPoint[0], firstPoint[1]))
            :  Point(coordinates: Position(0, 0)),
        zoom: firstPoint != null ? 12.0 : 1.0,
      ),
      onMapCreated: _onMapCreated,
      onStyleLoadedListener: _onStyleLoaded,
    );
  }

  void _onMapCreated(MapboxMap controller) async {
    mapboxMap = controller;
    try {
      _lineAnnotations.setMap(controller);
      _userLocationHandler.setMap(controller);
      
      final hasPermission = await _userLocationHandler.checkPermissions();
      if (!hasPermission) {
        setState(() {
          _errorMessage = 'Location permissions required';
          _isLoading = false;
        });
        return;
      }

      Future.delayed(const Duration(seconds: 1), () {
        if (mounted) _centerMapOnUser();
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error configuring map: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _centerMapOnUser() async {
    try {
      final position = await geo.Geolocator.getCurrentPosition();
      mapboxMap?.flyTo(
        CameraOptions(
          center: Point(
            coordinates: Position(position.longitude, position.latitude),
          ),
          zoom: 15,
        ),
        MapAnimationOptions(duration: 1000),
      );
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _errorMessage = 'Error getting location: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  Future<void> _onStyleLoaded(StyleLoadedEventData eventData) async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      await _lineAnnotations.initialize();
      await _userLocationHandler.initialize();
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _errorMessage = 'Error initializing map: ${e.toString()}';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _userLocationHandler.dispose();
    mapboxMap?.dispose();
    super.dispose();
  }
}