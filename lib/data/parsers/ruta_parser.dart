import '../models/linea_id_response.dart';

LineaIdResponse coordinatesToLineaIdResponse(List<List<double>> coordinates) {
  return LineaIdResponse(
    matchingId: null,
    lineaCodigo: null,
    lineaNombre: null,
    geometriaCompleta: GeometriaCompleta(
      type: 'LineString',
      crs: Crs(
        type: 'name',
        properties: Properties(name: 'EPSG:4326'),
      ),
      coordinates: coordinates,
    ),
    distanciaTotal: null,
    duracionTotal: null,
    numeroPoints: coordinates.length,
  );
}
