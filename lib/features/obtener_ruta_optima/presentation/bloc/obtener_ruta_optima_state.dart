part of 'obtener_ruta_optima_bloc.dart';

abstract class ObtenerRutaOptimaState extends Equatable {
  const ObtenerRutaOptimaState();  

  @override
  List<Object> get props => [];
}

class RutaInitial extends ObtenerRutaOptimaState {}

class RutaLoading extends ObtenerRutaOptimaState {}



class RutaError extends ObtenerRutaOptimaState {
  final String message;

  const RutaError(this.message);

  @override
  List<Object> get props => [message];
}
