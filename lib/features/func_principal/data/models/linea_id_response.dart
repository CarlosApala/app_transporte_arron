// data/models/linea_id_response.dart
class LineaIdResponse {
  final int? matchingId;
  final String? lineaCodigo;
  final String? lineaNombre;
  final GeometriaCompleta? geometriaCompleta;
  final double? distanciaTotal;
  final double? duracionTotal;
  final int? numeroPoints;

  LineaIdResponse({
    this.matchingId,
    this.lineaCodigo,
    this.lineaNombre,
    this.geometriaCompleta,
    this.distanciaTotal,
    this.duracionTotal,
    this.numeroPoints,
  });

  factory LineaIdResponse.fromJson(Map<String, dynamic> json) {
  return LineaIdResponse(
    matchingId: json['matching_id'],
    lineaCodigo: json['linea_codigo'],
    lineaNombre: json['linea_nombre'],
    geometriaCompleta: json['geometria_completa'] != null
        ? GeometriaCompleta.fromJson(json['geometria_completa'])
        : null,
    distanciaTotal: json['distancia_total']?.toDouble(),
    duracionTotal: json['duracion_total']?.toDouble(),
    numeroPoints: json['numero_points'],
  );
}
}

class GeometriaCompleta {
  final String? type;
  final Crs? crs;
  final List<List<double>>? coordinates;

  GeometriaCompleta({
    this.type,
    this.crs,
    this.coordinates,
  });

  factory GeometriaCompleta.fromJson(Map<String, dynamic> json) {
    return GeometriaCompleta(
      type: json['type'],
      crs: json['crs'] != null ? Crs.fromJson(json['crs']) : null,
      coordinates: json['coordinates'] != null
          ? List<List<double>>.from(json['coordinates']
              .map((x) => List<double>.from(x.map((x) => x.toDouble()))))
          : null,
    );
  }
}

class Crs {
  final String? type;
  final Properties? properties;

  Crs({
    this.type,
    this.properties,
  });

  factory Crs.fromJson(Map<String, dynamic> json) {
    return Crs(
      type: json['type'],
      properties: json['properties'] != null
          ? Properties.fromJson(json['properties'])
          : null,
    );
  }
}

class Properties {
  final String? name;

  Properties({
    this.name,
  });

  factory Properties.fromJson(Map<String, dynamic> json) {
    return Properties(
      name: json['name'],
    );
  }
}

