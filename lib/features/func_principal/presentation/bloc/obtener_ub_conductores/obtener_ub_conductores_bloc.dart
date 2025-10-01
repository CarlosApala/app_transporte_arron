import 'package:app_transporte/features/func_principal/domain/entities/conductor.dart';
import 'package:app_transporte/features/func_principal/domain/usecases/get_ubicaciones_actualizadas.dart';
import 'package:app_transporte/features/obtener_ruta_optima/domain/entities/ruta_entity.dart';
import 'package:app_transporte/features/obtener_ruta_optima/domain/usecases/get_ruta.dart';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'obtener_ub_conductores_event.dart';
part 'obtener_ub_conductores_state.dart';

class UbicacionesBloc extends Bloc<UbicacionesEvent, UbicacionesState> {
  final ObtenerUbiConducoresUseCase getUbicacionesActualizadas;

  final GetRuta getRuta;

  late Stream<List<Ubicacion>> _stream;

  UbicacionesBloc({required this.getUbicacionesActualizadas,required this.getRuta})
    : super(UbicacionesInitial()) {
    on<EscucharUbicaciones>((event, emit) async {
      emit(UbicacionesLoading());
      try {
        _stream = getUbicacionesActualizadas.call(); // Stream<List<Ubicacion>>
        await emit.forEach<List<Ubicacion>>(
          _stream,
          onData: (ubicaciones) => UbicacionesLoaded(ubicaciones),
          onError: (error, _) => UbicacionesError(error.toString()),
        );
      } catch (e) {
        emit(UbicacionesError(e.toString()));
      }
    });

    on<IniciarListaUbicacionConductores>((event, emit) async {
      emit(UbicacionesLoading());
      try {
        final ubicaciones =
            await getUbicacionesActualizadas.obtenerUbicacionesActuales();
        emit(
          UbicacionesLoaded(ubicaciones),
        ); // Aquí asumo que UbicacionesLoaded recibe lista
      } catch (e) {
        emit(UbicacionesError(e.toString()));
      }
    });
    on<FetchRuta>(_onFetchRuta);
  }

  Future<void> _onFetchRuta(FetchRuta event, Emitter<UbicacionesState> emit) async {
    emit(UbicacionesLoading() );
    try {
      final ruta = await getRuta(event.id, start: event.start, end: event.end);
      emit(OverRutaLoaded(ruta));
    } catch (e) {
      emit(UbicacionesError(e.toString()));
    }
  }
}
