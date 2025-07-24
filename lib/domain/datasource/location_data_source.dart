import 'package:geolocator/geolocator.dart';

abstract class LocationDataSource {
  Future<bool> isGpsEnabled();
  Future<LocationPermission> checkPermission();
  Future<LocationPermission> requestPermission();
  Future<Position> getCurrentPosition();
}