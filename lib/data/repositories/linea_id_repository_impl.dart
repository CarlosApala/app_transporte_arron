// data/repositories/linea_id_repository_impl.dart
import 'package:flutter/foundation.dart'; // compute
import 'package:flutter/services.dart'; // rootBundle

import '../../domain/entities/linea_id_entity.dart';
import '../../domain/repositories/linea_id_repository.dart';
import '../datasources/linea_id_remote_data_source.dart';
import '../models/linea_id_response.dart';

class LineaIdRepositoryImpl implements LineaIdRepository {
  final LineaIdRemoteDataSource remoteDataSource;

  LineaIdRepositoryImpl({required this.remoteDataSource});

  @override
  Future<LineaIdEntity> getLineaById(int id) async {
    final response = await remoteDataSource.getLineaById(id);
    return _mapResponseToEntity(response);
  }

  LineaIdEntity _mapResponseToEntity(LineaIdResponse response) {
    return LineaIdEntity(
      matchingId: response.matchingId,
      lineaCodigo: response.lineaCodigo,
      lineaNombre: response.lineaNombre,
      geometriaCompleta: response.geometriaCompleta != null
          ? GeometriaCompletaEntity(
              type: response.geometriaCompleta!.type,
              crs: response.geometriaCompleta!.crs != null
                  ? CrsEntity(
                      type: response.geometriaCompleta!.crs!.type,
                      properties: response.geometriaCompleta!.crs!.properties != null
                          ? PropertiesEntity(
                              name: response.geometriaCompleta!.crs!.properties!.name,
                            )
                          : null,
                    )
                  : null,
              coordinates: response.geometriaCompleta!.coordinates,
            )
          : null,
      distanciaTotal: response.distanciaTotal,
      duracionTotal: response.duracionTotal,
      numeroPoints: response.numeroPoints,
    );
  }
}
