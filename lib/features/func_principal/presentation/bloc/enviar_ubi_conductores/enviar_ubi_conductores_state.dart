part of 'enviar_ubi_conductores_bloc.dart';

abstract class UbicacionConductoresState {}

class UbicacionesInitial extends UbicacionConductoresState {}

class UbicacionEnviando extends UbicacionConductoresState {}

class UbicacionEnviada extends UbicacionConductoresState {}

class UbicacionError extends UbicacionConductoresState {
  final String mensaje;

  UbicacionError(this.mensaje);
}