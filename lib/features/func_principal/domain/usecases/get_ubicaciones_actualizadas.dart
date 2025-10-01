// domain/usecases/get_ubicaciones_actualizadas.dart

import 'package:app_transporte/features/func_principal/data/repositories/ubicaciones_repository.dart';
import 'package:app_transporte/features/func_principal/domain/entities/conductor.dart';


class ObtenerUbiConducoresUseCase {
  final ObtenerUbiConductoresRepository repository;

  ObtenerUbiConducoresUseCase(this.repository);

  Stream<List<Ubicacion>> call() {
    return repository.getUbicacionesActualizadas();
  }

  Future<List<Ubicacion>> obtenerUbicacionesActuales(){
    return repository.obtenerUbicacionesActuales();
  }
}
