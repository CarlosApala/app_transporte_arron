// presentation/bloc/linea_id_state.dart
part of 'linea_id_bloc.dart';



enum LineaIdStatus { initial, loading, success, failure }

class LineaIdState {
  final LineaIdStatus status;
  final LineaIdEntity? linea;
  final String? errorMessage;

  const LineaIdState({
    this.status = LineaIdStatus.initial,
    this.linea,
    this.errorMessage,
  });

  LineaIdState copyWith({
    LineaIdStatus? status,
    LineaIdEntity? linea,
    String? errorMessage,
  }) {
    return LineaIdState(
      status: status ?? this.status,
      linea: linea ?? this.linea,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}