

import 'package:app_transporte/features/func_principal/domain/usecases/get_user_location_usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'gps_event.dart';
import 'gps_state.dart';

class GpsBloc extends Bloc<GpsEvent, GpsState> {
  final GetUserLocationUseCase getUserLocationUseCase;
  
  

  GpsBloc(this.getUserLocationUseCase) : super(GpsInitial()) {
    on<ObtenerUbicacionEvent>(_onObtenerUbicacion);
    on<AddMarkerEvent>((event, emit) async{
      final add=await getUserLocationUseCase.obtnerUbicacion();

      print(add);
    },);
  }

  Future<void> _onObtenerUbicacion(
      ObtenerUbicacionEvent event, Emitter<GpsState> emit) async {
    final position = await getUserLocationUseCase.execute();
    
    if (position == null) {
      emit(GpsInitial());
    } else {
      emit(GpsEnabled(position: position));
    }
  }
}
