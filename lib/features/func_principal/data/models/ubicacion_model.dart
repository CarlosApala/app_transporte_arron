

import 'package:app_transporte/features/func_principal/data/models/conductor_models.dart';
import 'package:app_transporte/features/func_principal/domain/entities/conductor.dart';

class UbicacionModel extends Ubicacion {
  UbicacionModel({
    required double latitud,
    required double longitud,
    required ConductorModel conductor,
  }) : super(
          latitud: latitud,
          longitud: longitud,
          conductor: conductor,
        );

  factory UbicacionModel.fromJson(Map<String, dynamic> json) {
    return UbicacionModel(
      latitud: (json['latitud'] as num).toDouble(),
      longitud: (json['longitud'] as num).toDouble(),
      conductor: ConductorModel.fromJson(json['conductor']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitud': latitud,
      'longitud': longitud,
      'conductor': (conductor as ConductorModel).toJson(),
    };
  }
}
