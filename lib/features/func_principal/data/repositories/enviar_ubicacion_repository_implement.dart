
import 'package:app_transporte/features/func_principal/data/datasources/ubicaciones_remote_data_source.dart';

import 'package:app_transporte/features/func_principal/domain/repositories/ubicaciones_reposirtory.dart';


class EnviarUbicacionRepositoryImplement implements EnviarUbicacionRepository {
  final EnviarUbicacionRemoteDataSource remoteDataSource;

  EnviarUbicacionRepositoryImplement({required this.remoteDataSource});

  @override
  Future<void> enviarUbicacion({
    required double latitud,
    required double longitud,
    required String idConductor,
  }) {
    return remoteDataSource.enviarUbicacion(
      latitud: latitud,
      longitud: longitud,
      idConductor: idConductor,
    );
  }

  
}