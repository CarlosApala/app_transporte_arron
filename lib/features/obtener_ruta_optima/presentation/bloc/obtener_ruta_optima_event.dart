part of 'obtener_ruta_optima_bloc.dart';

abstract class ObtenerRutaOptimaEvent extends Equatable {
  const ObtenerRutaOptimaEvent();

  @override
  List<Object> get props => [];
}

class FetchRuta extends ObtenerRutaOptimaEvent {
  final int id;
  final List<double> start;
  final List<double> end;

  const FetchRuta({required this.id, required this.start, required this.end});

  @override
  List<Object> get props => [id, start, end];
}