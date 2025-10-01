
import 'package:geolocator/geolocator.dart';

abstract class LocationRepository {
  Future<bool> isGpsEnabled();
  Future<LocationPermission> getPermission();
  Future<Position> getUserLocation();
}