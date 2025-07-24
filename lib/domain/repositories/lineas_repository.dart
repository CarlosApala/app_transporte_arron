// domain/repositories/lineas_repository.dart
import '../entities/lineas_entity.dart';

abstract class LineasRepository {
  Future<List<LineasEntity>> getLineas({
    required int page,
    int perPage = 10,
  });
}