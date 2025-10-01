part of 'enviar_ubi_conductores_bloc.dart';

abstract class UbicacionConductoresEvent {}
class EnviarUbicacionEvent extends UbicacionConductoresEvent {
  final double latitud;
  final double longitud;

  EnviarUbicacionEvent({required this.latitud,required this.longitud});
}