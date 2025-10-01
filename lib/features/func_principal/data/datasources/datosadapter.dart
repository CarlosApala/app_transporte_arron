
import 'package:app_transporte/features/func_principal/data/models/linea_id_response.dart';
import 'package:app_transporte/features/func_principal/data/models/rutaResponde.dart';

LineaIdResponse rutaResponseToDatosLinea(Rutaresponse rutaResponse, {int? matchingId, String? lineaCodigo, String? lineaNombre}) {
  if (rutaResponse.matchings.isEmpty || rutaResponse.matchings.first.geometry == null) {
    return LineaIdResponse(
      matchingId: matchingId,
      lineaCodigo: lineaCodigo,
      lineaNombre: lineaNombre,
      geometriaCompleta: null,
      distanciaTotal: null,
      duracionTotal: null,
      numeroPoints: null,
    );
  }

  final matching = rutaResponse.matchings.first;
  final geometry = matching.geometry!;
  final coordinates = geometry.coordinates;

  return LineaIdResponse(
    matchingId: matchingId,
    lineaCodigo: lineaCodigo,
    lineaNombre: lineaNombre,
    geometriaCompleta: GeometriaCompleta(
      type: geometry.type,
      crs: Crs(
        type: "name",
        properties: Properties(name: "EPSG:4326"),
      ),
      coordinates: coordinates,
    ),
    distanciaTotal: matching.distance,
    duracionTotal: matching.duration,
    numeroPoints: coordinates.length,
  );
}
