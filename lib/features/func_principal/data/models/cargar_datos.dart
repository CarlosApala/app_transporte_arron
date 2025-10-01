import 'dart:convert';
import 'package:app_transporte/features/func_principal/data/models/rutaResponde.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:latlong2/latlong.dart';

Rutaresponse parseRutaFromMap(Map<String, dynamic> json) {
  return Rutaresponse.fromJson(json);
}


Future<Rutaresponse> cargarRutaDesdeAsset() async {
  final jsonStr = await rootBundle.loadString('assets/ruta.json');
  final Map<String, dynamic> jsonMap = jsonDecode(jsonStr);
  return compute(parseRutaFromMap, jsonMap); // <-- usa compute aquí
}



List<LatLng> obtenerRutaDesdeRutaresponse(Rutaresponse rutaResponse) {
  final matching = rutaResponse.matchings.first;
  final coords = matching.geometry?.coordinates ?? [];

  return coords.map((c) => LatLng(c[1], c[0])).toList(); // [lon, lat] → LatLng(lat, lon)
}
