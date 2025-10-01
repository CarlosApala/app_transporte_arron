import 'package:app_transporte/features/func_principal/domain/entities/linea_id_entity.dart';
import 'package:app_transporte/features/func_principal/domain/usecases/get_linea_by_id.dart';
import 'package:app_transporte/features/func_principal/presentation/screen/conductor_realtime_screen.dart';
import 'package:app_transporte/features/func_principal/presentation/screen/mapa_conductores_page.dart';
import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';

part 'linea_id_event.dart';
part 'linea_id_state.dart';

class LineaIdBloc extends Bloc<LineaIdEvent, LineaIdState> {
  final GetLineaById getLineaById;

  LineaIdBloc({required this.getLineaById}) : super(const LineaIdState()) {
    /* on<LoadLineaByIdEvent>(_onLoadLineaById); */
    on<NavigateToLineaMapEvent>(_onNavigateToLineaMap);
    on<NavigateToMapaConductoresEvent>(_onNavigateToMapaConductores);
  }


  Future<void> _onNavigateToMapaConductores(
    NavigateToMapaConductoresEvent event,
    Emitter<LineaIdState> emit,
  ) async {
      emit(state.copyWith(status: LineaIdStatus.loading)); // Indica que estás cargando
    try {
      final linea = await getLineaById.execute(event.id);
      if (linea == null) return;

      Navigator.of(event.context).push(
        MaterialPageRoute(builder: (_) => MapaConductoresPage(linea: linea)),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: LineaIdStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> _onNavigateToLineaMap(
    NavigateToLineaMapEvent event,
    Emitter<LineaIdState> emit,
  ) async {
    try {
      final linea = await getLineaById.execute(event.id);
      if (linea == null) return;

      Navigator.of(event.context).push(
        MaterialPageRoute(builder: (_) => ConductorRealtimeScreen(linea: linea)),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: LineaIdStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }
}
