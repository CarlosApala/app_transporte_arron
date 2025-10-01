// domain/use_cases/get_linea_by_id.dart


import 'package:app_transporte/features/func_principal/domain/repositories/linea_id_repository.dart';

import '../entities/linea_id_entity.dart';


class GetLineaById {
  final LineaIdRepository repository;

  GetLineaById(this.repository);

  Future<LineaIdEntity> execute(int id) {
      return repository.getLineaById(id);
  }
}