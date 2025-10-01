// domain/entities/ruta.dart
class Ruta {
  final List<List<double>> coordinates;
  final List<double> startPoint;
  final List<double> endPoint;

  Ruta({
    required this.coordinates,
    required this.startPoint,
    required this.endPoint,
  });
}
