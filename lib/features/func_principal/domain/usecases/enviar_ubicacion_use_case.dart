import 'package:app_transporte/features/func_principal/domain/repositories/ubicaciones_reposirtory.dart';


class EnviarUbicacion {
  final EnviarUbicacionRepository repository;

  EnviarUbicacion(this.repository);

  Future<void> call({
    required double latitud,
    required double longitud,
    required String idConductor,
  }) {
    return repository.enviarUbicacion(
      latitud: latitud,
      longitud: longitud,
      idConductor: idConductor,
    );
  }
}
