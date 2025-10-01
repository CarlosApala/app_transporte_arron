// domain/entities/conductor.dart
class Conductor {
  final String idConductor;
  final String nombreConductor;
  final String modelovehiculo;
  final String matricula;
  final String colorVhiculo;

  Conductor({
    required this.idConductor,
    required this.nombreConductor,
    required this.matricula,
    required this.modelovehiculo,
    required this.colorVhiculo,
  });
}

// domain/entities/ubicacion.dart
class Ubicacion {
  final double latitud;
  final double longitud;
  final Conductor conductor;

  Ubicacion({
    required this.latitud,
    required this.longitud,
    required this.conductor,
  });
}
