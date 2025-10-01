import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserLocationHandler {
  MapboxMap? _mapboxMap;
  PointAnnotationManager? _pointManager;
  final LocationService _locationService = LocationService();
  
  StreamSubscription<geo.Position>? _positionSubscription;
  StreamSubscription<double>? _compassSubscription;
  Timer? _debounceTimer;
  
  double? _heading;
  Uint8List? _userIconData;
  Uint8List? _rotatedUserIcon;
  PointAnnotation? _userMarker;
  bool _isInitialized = false;

  void setMap(MapboxMap mapboxMap) {
    _mapboxMap = mapboxMap;
    if (_mapboxMap != null && !_isInitialized) {
      initialize();
    }
  }

  Future<void> initialize() async {
    if (_mapboxMap == null || _isInitialized) return;

    try {
      await _loadUserIcon();
      _pointManager = await _mapboxMap!.annotations.createPointAnnotationManager();
      _startCompassListener();
      await _startUserLocationStream();
      _isInitialized = true;
    } catch (e) {
      throw Exception('Error initializing UserLocationHandler: $e');
    }
  }

  Future<void> _loadUserIcon() async {
    try {
      final ByteData byteData = await rootBundle.load('assets/icon_conductor.png');
      _userIconData = byteData.buffer.asUint8List();
      _rotatedUserIcon = _userIconData;
    } catch (e) {
      throw Exception('Error loading user icon: $e');
    }
  }

  void _startCompassListener() {
    _compassSubscription = FlutterCompass.events?.listen((event) {
      if (event.heading != null) {
        _heading = event.heading!;
        _updateUserIconRotation();
      }
    }) as StreamSubscription<double>?;
  }

  Future<void> _updateUserIconRotation() async {
    if (_userIconData == null || _userMarker == null || _pointManager == null) return;

    _rotatedUserIcon = await _rotateIcon(_userIconData!, _heading ?? 0);
    
    final updatedMarker = PointAnnotation(
      id: _userMarker!.id,
      geometry: _userMarker!.geometry,
      image: _rotatedUserIcon,
      iconSize: 1.5,
    );

    await _pointManager!.update(updatedMarker);
    _userMarker = updatedMarker;
  }

  Future<Uint8List> _rotateIcon(Uint8List imageData, double angle) async {
    try {
      final codec = await ui.instantiateImageCodec(imageData);
      final frame = await codec.getNextFrame();
      final image = frame.image;

      final recorder = ui.PictureRecorder();
      final canvas = ui.Canvas(recorder);
      final center = Offset(image.width / 2, image.height / 2);

      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle * (pi / 180));
      canvas.translate(-center.dx, -center.dy);
      canvas.drawImage(image, Offset.zero, ui.Paint());

      final picture = recorder.endRecording();
      final transformedImage = await picture.toImage(image.width, image.height);
      final byteData = await transformedImage.toByteData(format: ui.ImageByteFormat.png);

      return byteData!.buffer.asUint8List();
    } catch (e) {
      throw Exception('Error rotating icon: $e');
    }
  }

  Future<void> _startUserLocationStream() async {
    final permission = await _checkLocationPermission();
    if (!permission) return;

    _positionSubscription = geo.Geolocator.getPositionStream(
      locationSettings: const geo.LocationSettings(
        accuracy: geo.LocationAccuracy.bestForNavigation,
        distanceFilter: 5,
      ),
    ).listen(_onPositionUpdate);
  }

  Future<bool> checkPermissions() async {
    try {
      final serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return false;

      var permission = await geo.Geolocator.checkPermission();
      if (permission == geo.LocationPermission.denied) {
        permission = await geo.Geolocator.requestPermission();
      }
      return permission == geo.LocationPermission.whileInUse || 
             permission == geo.LocationPermission.always;
    } catch (e) {
      return false;
    }
  }

  Future<bool> _checkLocationPermission() async {
    final serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    var permission = await geo.Geolocator.checkPermission();
    if (permission == geo.LocationPermission.denied) {
      permission = await geo.Geolocator.requestPermission();
      if (permission == geo.LocationPermission.denied) return false;
    }

    return permission == geo.LocationPermission.whileInUse || 
           permission == geo.LocationPermission.always;
  }

  Future<void> _onPositionUpdate(geo.Position position) async {
    if (_pointManager == null) return;

    final userPoint = Point(coordinates: Position(position.longitude, position.latitude));
    final icon = await _getCurrentIcon();

    _userMarker = await _updateOrCreateMarker(_userMarker, userPoint, icon);
    _debounceSaveLocation(position);
    _updateCameraPosition(position);
  }

  Future<Uint8List?> _getCurrentIcon() async {
    if (_userIconData == null) return null;
    if (_heading == null) return _userIconData;
    return await _rotateIcon(_userIconData!, _heading!);
  }

  Future<PointAnnotation?> _updateOrCreateMarker(
    PointAnnotation? existingMarker,
    Point point,
    Uint8List? icon,
  ) async {
    if (existingMarker == null) {
      return await _pointManager!.create(
        PointAnnotationOptions(
          geometry: point,
          image: icon ?? _userIconData,
          iconSize: 1.5,
          iconAnchor: IconAnchor.BOTTOM,
        ),
      );
    } else {
      final updatedMarker = PointAnnotation(
        id: existingMarker.id,
        geometry: point,
        image: icon ?? _userIconData,
        iconSize: 1.5,
      );
      await _pointManager!.update(updatedMarker);
      return updatedMarker;
    }
  }

  void _debounceSaveLocation(geo.Position position) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 10), () {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        _locationService.saveLocation(
          driverId: user.id,
          latitude: position.latitude,
          longitude: position.longitude,
        );
      }
    });
  }

  void _updateCameraPosition(geo.Position position) {
    if (_mapboxMap == null) return;
    
    _mapboxMap?.flyTo(
      CameraOptions(
        center: Point(
          coordinates: Position(position.longitude, position.latitude),
        ),
        zoom: 15,
      ),
      MapAnimationOptions(duration: 500),
    );
  }

  void dispose() {
    _positionSubscription?.cancel();
    _compassSubscription?.cancel();
    _debounceTimer?.cancel();
    _pointManager = null;
    _userMarker = null;
    _isInitialized = false;
  }
}

class LocationService {
  Future<void> saveLocation({
    required String driverId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      await Supabase.instance.client.from('locations').upsert({
        'driver_id': driverId,
        'latitude': latitude,
        'longitude': longitude,
        'update_date': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Error saving location: $e');
    }
  }
}