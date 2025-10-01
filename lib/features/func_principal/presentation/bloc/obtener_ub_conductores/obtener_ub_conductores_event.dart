part of 'obtener_ub_conductores_bloc.dart';

abstract class UbicacionesEvent {}

class EscucharUbicaciones extends UbicacionesEvent {}

class IniciarListaUbicacionConductores extends UbicacionesEvent{}

class FetchRuta extends UbicacionesEvent {
  final int id;
  final List<double> start;
  final List<double> end;

  FetchRuta({required this.id, required this.start, required this.end});

  @override
  List<Object> get props => [id, start, end];
}