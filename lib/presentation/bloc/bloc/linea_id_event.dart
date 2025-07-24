// presentation/bloc/linea_id_event.dart
part of 'linea_id_bloc.dart';

abstract class LineaIdEvent {}

class LoadLineaByIdEvent extends LineaIdEvent {
  final int id;

  LoadLineaByIdEvent(this.id);
}

class NavigateToLineaMapEvent extends LineaIdEvent {
  final int id;
  final BuildContext context;

  NavigateToLineaMapEvent(this.id,this.context);
}

class NavigateToMapaConductoresEvent extends LineaIdEvent {
  final int id;
  final BuildContext context;

  NavigateToMapaConductoresEvent(this.id,this.context);
}
