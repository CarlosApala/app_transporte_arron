  // gps_data_source.dart



import 'package:geolocator/geolocator.dart';

abstract class GpsDataRepository {
  Future<Position?> obtenerUbicacionActual();
}
