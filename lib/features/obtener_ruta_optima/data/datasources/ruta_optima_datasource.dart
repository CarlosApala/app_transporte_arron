
// data/datasources/ruta_data_source.dart
import 'dart:convert';
import 'dart:math';
import 'package:app_transporte/features/func_principal/data/models/linea_id_response.dart';
import 'package:app_transporte/features/func_principal/data/parsers/ruta_parser.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';


abstract class RutaDataSource {
  Future<LineaIdResponse> getRuta(int id, {required List<double> start, required List<double> end});
}

class RutaDataSourceMock implements RutaDataSource {
  @override
  Future<LineaIdResponse> getRuta(int id, {required List<double> start, required List<double> end}) async {
    final jsonString = await rootBundle.loadString('assets/coordinates.json');

    final response = await compute(_parseAndSelectSegment, {
      'json': jsonString,
      'start': start,
      'end': end,
    });

    return response;
  }

  static LineaIdResponse _parseAndSelectSegment(Map<String, dynamic> params) {
    final jsonString = params['json'] as String;
    final List<double> start = List<double>.from(params['start']);
    final List<double> end = List<double>.from(params['end']);

    final Map<String, dynamic> jsonMap = jsonDecode(jsonString);
    final List<List<dynamic>> rawCoords = List<List<dynamic>>.from(jsonMap['coordinates']);
    final List<List<double>> coordinates = rawCoords
        .map((point) => point.map((e) => (e as num).toDouble()).toList())
        .toList();

    double distance(List<double> p1, List<double> p2) {
      const R = 6371000;
      final lat1 = p1[1] * pi / 180;
      final lon1 = p1[0] * pi / 180;
      final lat2 = p2[1] * pi / 180;
      final lon2 = p2[0] * pi / 180;

      final dLat = lat2 - lat1;
      final dLon = lon2 - lon1;
      final a = sin(dLat / 2) * sin(dLat / 2) +
          cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
      final c = 2 * atan2(sqrt(a), sqrt(1 - a));
      return R * c;
    }

    int closestIndex(List<double> target) {
      double minDist = double.infinity;
      int idx = 0;
      for (int i = 0; i < coordinates.length; i++) {
        final dist = distance(coordinates[i], target);
        if (dist < minDist) {
          minDist = dist;
          idx = i;
        }
      }
      return idx;
    }

    final startIndex = closestIndex(start);
    final endIndex = closestIndex(end);
    final subRoute = coordinates.sublist(min(startIndex, endIndex), max(startIndex, endIndex) + 1);

    return coordinatesToLineaIdResponse(subRoute);
  }
}
