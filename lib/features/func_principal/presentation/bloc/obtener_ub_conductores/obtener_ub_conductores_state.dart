part of 'obtener_ub_conductores_bloc.dart';

abstract class UbicacionesState {}

class UbicacionesInitial extends UbicacionesState {}

class UbicacionesLoading extends UbicacionesState {}

class UbicacionesLoaded extends UbicacionesState {
  final List<Ubicacion> ubicacion;

  UbicacionesLoaded(this.ubicacion);
}

class OverRutaLoaded extends UbicacionesState {
  final Ruta ruta;

  OverRutaLoaded(this.ruta);

  @override
  List<Object> get props => [ruta];
}

class UbicacionesError extends UbicacionesState {
  final String message;

  UbicacionesError(this.message);
}
