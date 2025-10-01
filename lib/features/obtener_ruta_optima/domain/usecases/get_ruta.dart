// domain/usecases/get_ruta.dart
import 'package:app_transporte/features/obtener_ruta_optima/domain/entities/ruta_entity.dart';
import '../repositories/ruta_repository.dart';

class GetRuta {
  final RutaRepository repository;

  GetRuta(this.repository);

  Future<Ruta> call(int id, {required List<double> start, required List<double> end}) {
    return repository.getRutaById(id, start: start, end: end);
  }
}
