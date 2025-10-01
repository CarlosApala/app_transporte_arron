
import 'package:app_transporte/features/func_principal/domain/repositories/gps_data_repository.dart';
import 'package:app_transporte/features/func_principal/domain/repositories/localRepository.dart';
import 'package:geolocator/geolocator.dart';


class GetUserLocationUseCase {
  final LocationRepository repository;
  final GpsDataRepository gpsDataRepository;

  GetUserLocationUseCase(this.repository,this.gpsDataRepository);

  Future<Position?> execute() async {
    final isGpsEnabled = await repository.isGpsEnabled();
    if (!isGpsEnabled) return null;

    final permission = await repository.getPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) return null;

    return await repository.getUserLocation();
  }

  Future<Position?> obtnerUbicacion() async {
    return await gpsDataRepository.obtenerUbicacionActual();
  }

  
}

