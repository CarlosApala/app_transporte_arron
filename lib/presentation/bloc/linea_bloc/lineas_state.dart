part of 'lineas_bloc.dart';

// presentation/bloc/lineas_state.dart
// presentation/bloc/lineas_state.dart
class LineasState {
  final bool isLoading;
  final bool isLoadingMore;
  final List<LineasEntity> lineas;
  final bool hasReachedMax;
  final String? errorMessage;

  LineasState({
    this.isLoading = false,
    this.isLoadingMore = false,
    this.lineas = const [],
    this.hasReachedMax = false,
    this.errorMessage,
  });

  LineasState copyWith({
    bool? isLoading,
    bool? isLoadingMore,
    List<LineasEntity>? lineas,
    bool? hasReachedMax,
    String? errorMessage,
  }) {
    return LineasState(
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      lineas: lineas ?? this.lineas,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}