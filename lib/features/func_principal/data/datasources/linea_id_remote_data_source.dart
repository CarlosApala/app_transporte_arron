// data/datasources/linea_id_remote_data_source.dart
import 'dart:convert';
import 'package:app_transporte/features/func_principal/data/datasources/datosadapter.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import '../models/linea_id_response.dart';
import '../models/rutaResponde.dart';
import '../parsers/ruta_parser.dart'; // Aquí debe estar `rutaResponseToDatosLinea`

abstract class LineaIdRemoteDataSource {
  Future<LineaIdResponse> getLineaById(int id);
}


class LineaIdRemoteDataSourceMock implements LineaIdRemoteDataSource {
  @override
  Future<LineaIdResponse> getLineaById(int id) async {
    final jsonString = await rootBundle.loadString('assets/coordinates.json');

    final response = await compute(_parseAndAdaptCoordinates, jsonString);

    return response;
  }

  static LineaIdResponse _parseAndAdaptCoordinates(String jsonString) {
    final Map<String, dynamic> jsonMap = jsonDecode(jsonString);

    final List<List<dynamic>> rawCoords = List<List<dynamic>>.from(jsonMap['coordinates']);

    // Convertimos dinámicos a List<List<double>>
    final List<List<double>> coordinates = rawCoords
        .map((point) => point.map((e) => (e as num).toDouble()).toList())
        .toList();

    return coordinatesToLineaIdResponse(coordinates);
  }
}