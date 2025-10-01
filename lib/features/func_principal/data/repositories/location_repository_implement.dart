/* 
import 'package:app_transporte/domain/datasource/location_data_source.dart';
import 'package:app_transporte/domain/repositories/localRepository.dart';

import 'package:geolocator/geolocator.dart';



class LocationRepositoryImpl implements LocationRepository {
  final LocationDataSource dataSource;

  LocationRepositoryImpl(this.dataSource);

  @override
  Future<bool> isGpsEnabled() => dataSource.isGpsEnabled();

  @override
  Future<LocationPermission> getPermission() async {
    LocationPermission permission = await dataSource.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await dataSource.requestPermission();
    }
    return permission;
  }

  @override
  Future<Position> getUserLocation() async {
    return await dataSource.getCurrentPosition();
  }
}

 */