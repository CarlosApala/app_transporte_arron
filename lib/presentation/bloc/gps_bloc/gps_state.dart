import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';

/// Modelo para representar un marcador
class GpsMarker extends Equatable {
  final String id;
  final double latitude;
  final double longitude;

  const GpsMarker({
    required this.id,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object> get props => [id, latitude, longitude];
}

/// Clase base para los estados de GPS
sealed class GpsState extends Equatable {
  final bool isGpsEnabled;
  final Position? position;

  const GpsState({this.isGpsEnabled = false, this.position});

  @override
  List<Object?> get props => [isGpsEnabled, position];
}

/// Estado inicial sin datos
class GpsInitial extends GpsState {
  const GpsInitial() : super(isGpsEnabled: false, position: null);
}

/// Estado cuando el GPS está habilitado y hay marcadores
class GpsEnabled extends GpsState {
  final String message;
  final List<GpsMarker> markers;

  const GpsEnabled({
    required Position position,
    this.message = "",
    this.markers = const [],
  }) : super(isGpsEnabled: true, position: position);

  @override
  List<Object?> get props => super.props..addAll([message, markers]);
}

/// Estado cuando el GPS está deshabilitado
class GpsDisabled extends GpsState {
  const GpsDisabled() : super(isGpsEnabled: false, position: null);
}

/// Estado de error
class GpsError extends GpsState {
  final String errorMessage;
  const GpsError({required this.errorMessage})
      : super(isGpsEnabled: false, position: null);

  @override
  List<Object?> get props => super.props..add(errorMessage);
}
