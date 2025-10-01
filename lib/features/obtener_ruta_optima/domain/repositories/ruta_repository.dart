// domain/repositories/ruta_repository.dart


import 'package:app_transporte/features/obtener_ruta_optima/domain/entities/ruta_entity.dart';

abstract class RutaRepository {
  Future<Ruta> getRutaById(int id, {required List<double> start, required List<double> end});
}
