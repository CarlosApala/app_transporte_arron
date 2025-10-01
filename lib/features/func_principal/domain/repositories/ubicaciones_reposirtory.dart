
abstract class EnviarUbicacionRepository {
  Future<void> enviarUbicacion({
    required double latitud,
    required double longitud,
    required String idConductor,
  });
}
