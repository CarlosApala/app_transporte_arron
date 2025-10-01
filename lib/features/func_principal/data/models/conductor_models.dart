// data/models/conductor_model.dart
import '../../domain/entities/conductor.dart';

class ConductorModel extends Conductor {
  ConductorModel({
    required String idConductor,
    required String nombreConductor,
    required String modelovehiculo,
    required String matricula,
    required String colorVhiculo,
  }) : super(
          idConductor: idConductor,
          nombreConductor: nombreConductor,
          modelovehiculo: modelovehiculo,
          matricula:matricula,
          colorVhiculo: colorVhiculo,
        );

  factory ConductorModel.fromJson(Map<String, dynamic> json) {
    return ConductorModel(
      idConductor: json['id'],
      nombreConductor: json['nombre'],
      matricula: json['matricula'],
      modelovehiculo: json['modelo'],
      colorVhiculo: json['color'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': idConductor,
      'nombre': nombreConductor,
      'modelo': modelovehiculo,
      'color': colorVhiculo,
      'matricula':matricula
    };
  }
}

// data/models/ubicacion_model.dart
