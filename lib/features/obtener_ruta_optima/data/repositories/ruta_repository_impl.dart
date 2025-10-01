
// data/repositories/ruta_repository_impl.dart
import 'package:app_transporte/features/obtener_ruta_optima/data/datasources/ruta_optima_datasource.dart';

import '../../domain/entities/ruta_entity.dart';
import '../../domain/repositories/ruta_repository.dart';


class RutaRepositoryImpl implements RutaRepository {
  final RutaDataSource dataSource;

  RutaRepositoryImpl({required this.dataSource});

  @override
  Future<Ruta> getRutaById(int id, {required List<double> start, required List<double> end}) async {
    final response = await dataSource.getRuta(id, start: start, end: end);
    final coordinates = response.geometriaCompleta?.coordinates ?? [];

    return Ruta(
      coordinates: coordinates,
      startPoint: start,
      endPoint: end,
    );
  }
}
