// domain/use_cases/get_lineas.dart
import '../entities/lineas_entity.dart';
import '../repositories/lineas_repository.dart';

class GetLineas {
  final LineasRepository repository;

  GetLineas(this.repository);

  Future<List<LineasEntity>> execute({required int page, int perPage = 10}) {
    return repository.getLineas(page: page, perPage: perPage);
  }
}