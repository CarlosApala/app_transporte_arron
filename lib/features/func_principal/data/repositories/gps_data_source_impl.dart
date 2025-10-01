/* // gps_data_source_impl.dart


import 'package:app_transporte/domain/repositories/gps_data_repository.dart';
import 'package:geolocator/geolocator.dart';


class GpsDataSourceImpl implements GpsDataRepository{
  @override
  Future<Position?> obtenerUbicacionActual() async {
    bool servicioActivo = await Geolocator.isLocationServiceEnabled();
    if (!servicioActivo) {
      return null; // o lanzar una excepción si es necesario
    }

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }
}
 */