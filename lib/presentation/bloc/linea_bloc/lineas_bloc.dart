

import 'package:app_transporte/domain/entities/lineas_entity.dart';
import 'package:app_transporte/domain/usecases/get_lineas.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'lineas_event.dart';
part 'lineas_state.dart';


class LineasBloc extends Bloc<LineasEvent, LineasState> {
  final GetLineas getLineas;
  int _currentPage = 0;
  bool _isFetching = false;

  LineasBloc({required this.getLineas}) : super(LineasState()) {
    on<FetchLineasEvent>(_onFetchLineas);
  }

  Future<void> _onFetchLineas(FetchLineasEvent event, Emitter<LineasState> emit) async {
    // Evitar múltiples llamadas simultáneas
    if (_isFetching) return;
    _isFetching = true;

    try {
      if (event.refresh) {
        _currentPage = 0;
        emit(state.copyWith(
          isLoading: true,
          lineas: [],
          hasReachedMax: false,
          errorMessage: null,
        ));
      } else if (state.hasReachedMax) {
        _isFetching = false;
        return;
      }

      if (!event.refresh) {
        emit(state.copyWith(isLoadingMore: true));
      }

      final lineas = await getLineas.execute(
        page: _currentPage,
        perPage: 10,
      );

      emit(state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        lineas: event.refresh
            ? lineas
            : [...state.lineas, ...lineas],
        hasReachedMax: lineas.isEmpty,
      ));

      if (lineas.isNotEmpty) _currentPage++;
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        isLoadingMore: false,
        errorMessage: e.toString(),
      ));
    } finally {
      _isFetching = false;
    }
  }
}