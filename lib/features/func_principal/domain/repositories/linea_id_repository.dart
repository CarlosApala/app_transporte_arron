// domain/repositories/linea_id_repository.dart
import '../entities/linea_id_entity.dart';

abstract class LineaIdRepository {
  Future<LineaIdEntity> getLineaById(int id);
}