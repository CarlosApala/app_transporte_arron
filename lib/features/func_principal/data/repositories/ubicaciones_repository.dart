// domain/repositories/ubicaciones_repository.dart


import 'package:app_transporte/features/func_principal/data/datasources/obtner_ubicaciones_conductores_data_source.dart';
import 'package:app_transporte/features/func_principal/domain/entities/conductor.dart';

abstract class ObtenerUbiConductoresRepository {
  Stream<List<Ubicacion>> getUbicacionesActualizadas();
  Future<List<Ubicacion>> obtenerUbicacionesActuales();
}



class ObtenerUbiConductoresRepositoryImpl implements ObtenerUbiConductoresRepository {
  final ObtenerUbiConductorRemoteDataSource remoteDataSource;

  ObtenerUbiConductoresRepositoryImpl({required this.remoteDataSource});

  @override
  Stream<List<Ubicacion>> getUbicacionesActualizadas() {
    return remoteDataSource.ubicacionesActualizadas();
  }
  
  @override
  Future<List<Ubicacion>> obtenerUbicacionesActuales() {
    // TODO: implement obtenerUbicacionesActuales
    return remoteDataSource.obtenerUbicacionesActuales();
  }

  

}
