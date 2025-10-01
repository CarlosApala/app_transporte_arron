import 'package:app_transporte/core/dependency_injection.dart';
import 'package:app_transporte/features/func_principal/domain/entities/conductor.dart';
import 'package:app_transporte/features/func_principal/domain/usecases/enviar_ubicacion_use_case.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'enviar_ubi_conductores_event.dart';
part 'enviar_ubi_conductores_state.dart';

class UbicacionConductoresBloc
    extends Bloc<UbicacionConductoresEvent, UbicacionConductoresState> {
  final EnviarUbicacion enviarUbicacionUseCase;

  UbicacionConductoresBloc({required this.enviarUbicacionUseCase})
    : super(UbicacionesInitial()) {
    on<EnviarUbicacionEvent>((event, emit) async {
      emit(UbicacionEnviando());
      try {
        //final supabase=locator<SupabaseClient>();
        final supabase = Supabase.instance.client;

        await enviarUbicacionUseCase.call(
          idConductor: supabase.auth.currentUser!.id,
          latitud: event.latitud,
          longitud: event.longitud,
        );
        emit(UbicacionEnviada());
      } catch (e) {
        emit(UbicacionError(e.toString()));
      }
    });
  }
}
