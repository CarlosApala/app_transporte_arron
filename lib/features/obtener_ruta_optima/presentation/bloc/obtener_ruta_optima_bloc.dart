import 'package:app_transporte/features/obtener_ruta_optima/domain/entities/ruta_entity.dart';
import 'package:app_transporte/features/obtener_ruta_optima/domain/usecases/get_ruta.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'obtener_ruta_optima_event.dart';
part 'obtener_ruta_optima_state.dart';

class ObtenerRutaOptimaBloc extends Bloc<ObtenerRutaOptimaEvent, ObtenerRutaOptimaState> {
    final GetRuta getRuta;

  ObtenerRutaOptimaBloc({required this.getRuta}) : super(RutaInitial()) {
     ///   on<FetchRuta>(_onFetchRuta);

  }
/*    Future<void> _onFetchRuta(FetchRuta event, Emitter<ObtenerRutaOptimaState> emit) async {
    emit(RutaLoading());
    try {
      final ruta = await getRuta(event.id, start: event.start, end: event.end);
      emit(RutaLoaded(ruta));
    } catch (e) {
      emit(RutaError(e.toString()));
    }
  } */
}
