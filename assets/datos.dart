class DatosLinea {
    DatosLinea({
        required this.matchingId,
        required this.lineaCodigo,
        required this.lineaNombre,
        required this.geometriaCompleta,
        required this.distanciaTotal,
        required this.duracionTotal,
        required this.numeroPoints,
    });

    final int? matchingId;
    final String? lineaCodigo;
    final String? lineaNombre;
    final GeometriaCompleta? geometriaCompleta;
    final double? distanciaTotal;
    final double? duracionTotal;
    final int? numeroPoints;

    factory DatosLinea.fromJson(Map<String, dynamic> json){
        return DatosLinea(
            matchingId: json["matching_id"],
            lineaCodigo: json["linea_codigo"],
            lineaNombre: json["linea_nombre"],
            geometriaCompleta: json["geometria_completa"] == null ? null : GeometriaCompleta.fromJson(json["geometria_completa"]),
            distanciaTotal: json["distancia_total"],
            duracionTotal: json["duracion_total"],
            numeroPoints: json["numero_points"],
        );
    }

    Map<String, dynamic> toJson() => {
        "matching_id": matchingId,
        "linea_codigo": lineaCodigo,
        "linea_nombre": lineaNombre,
        "geometria_completa": geometriaCompleta?.toJson(),
        "distancia_total": distanciaTotal,
        "duracion_total": duracionTotal,
        "numero_points": numeroPoints,
    };

}

class GeometriaCompleta {
    GeometriaCompleta({
        required this.type,
        required this.crs,
        required this.coordinates,
    });

    final String? type;
    final Crs? crs;
    final List<List<double>> coordinates;

    factory GeometriaCompleta.fromJson(Map<String, dynamic> json){
        return GeometriaCompleta(
            type: json["type"],
            crs: json["crs"] == null ? null : Crs.fromJson(json["crs"]),
            coordinates: json["coordinates"] == null ? [] : List<List<double>>.from(json["coordinates"]!.map((x) => x == null ? [] : List<double>.from(x!.map((x) => x)))),
        );
    }

    Map<String, dynamic> toJson() => {
        "type": type,
        "crs": crs?.toJson(),
        "coordinates": coordinates.map((x) => x.map((x) => x).toList()).toList(),
    };

}

class Crs {
    Crs({
        required this.type,
        required this.properties,
    });

    final String? type;
    final Properties? properties;

    factory Crs.fromJson(Map<String, dynamic> json){
        return Crs(
            type: json["type"],
            properties: json["properties"] == null ? null : Properties.fromJson(json["properties"]),
        );
    }

    Map<String, dynamic> toJson() => {
        "type": type,
        "properties": properties?.toJson(),
    };

}

class Properties {
    Properties({
        required this.name,
    });

    final String? name;

    factory Properties.fromJson(Map<String, dynamic> json){
        return Properties(
            name: json["name"],
        );
    }

    Map<String, dynamic> toJson() => {
        "name": name,
    };

}
