part of 'lineas_bloc.dart';

// presentation/bloc/lineas_event.dart
abstract class LineasEvent {}

class FetchLineasEvent extends LineasEvent {
  final bool refresh;

  FetchLineasEvent({this.refresh = false});
}