import 'package:equatable/equatable.dart';

abstract class GpsEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class ObtenerUbicacionEvent extends GpsEvent {}

class AddMarkerEvent extends GpsEvent{}