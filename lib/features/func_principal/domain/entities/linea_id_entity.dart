// domain/entities/linea_id_entity.dart
class LineaIdEntity {
  final int? matchingId;
  final String? lineaCodigo;
  final String? lineaNombre;
  final GeometriaCompletaEntity? geometriaCompleta;
  final double? distanciaTotal;
  final double? duracionTotal;
  final int? numeroPoints;

  LineaIdEntity({
    this.matchingId,
    this.lineaCodigo,
    this.lineaNombre,
    this.geometriaCompleta,
    this.distanciaTotal,
    this.duracionTotal,
    this.numeroPoints,
  });
}

class GeometriaCompletaEntity {
  final String? type;
  final CrsEntity? crs;
  final List<List<double>>? coordinates;

  GeometriaCompletaEntity({
    this.type,
    this.crs,
    this.coordinates,
  });
}

class CrsEntity {
  final String? type;
  final PropertiesEntity? properties;

  CrsEntity({
    this.type,
    this.properties,
  });
}

class PropertiesEntity {
  final String? name;

  PropertiesEntity({
    this.name,
  });
}