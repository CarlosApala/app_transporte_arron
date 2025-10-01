import 'dart:async';
import 'package:app_transporte/features/func_principal/data/models/conductor_models.dart';
import 'package:app_transporte/features/func_principal/domain/entities/conductor.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/ubicacion_model.dart';

abstract class ObtenerUbiConductorRemoteDataSource {
  Stream<List<Ubicacion>> ubicacionesActualizadas();
  Future<List<Ubicacion>> obtenerUbicacionesActuales();
}

class ObtenerUbiConductorRemoteDataSourceImpl
    implements ObtenerUbiConductorRemoteDataSource {
  final SupabaseClient supabase;
  RealtimeChannel? _channel;

  ObtenerUbiConductorRemoteDataSourceImpl(this.supabase);

  @override
  Stream<List<Ubicacion>> ubicacionesActualizadas() {
    final List<UbicacionModel> _ubicaciones = [];

    final controller = StreamController<List<UbicacionModel>>();

    _channel =
        supabase
            .channel('ubicaciones_changes')
            .onPostgresChanges(
              event: PostgresChangeEvent.update,
              schema: 'public',
              table: 'ubicaciones',
              callback: (payload) async {
                final data = payload.newRecord;
                if (data != null && data.containsKey('ultima_actualizacion')) {
                  final int idConductor = data['id'];

                  try {
                    final response =
                        await supabase
                            .from('ubicaciones')
                            .select(
                              'latitud, longitud, conductor:conductor_id(id, nombre, modelo, color, matricula)',
                            )
                            .eq('conductor_id', idConductor)
                            .single();

                    final ubicacion = UbicacionModel.fromJson(response);

                    // Actualiza la lista local: reemplaza o agrega
                    final index = _ubicaciones.indexWhere(
                      (u) =>
                          u.conductor.idConductor ==
                          ubicacion.conductor.idConductor,
                    );
                    if (index >= 0) {
                      _ubicaciones[index] = ubicacion;
                    } else {
                      _ubicaciones.add(ubicacion);
                    }

                    // Emite la lista completa actualizada
                    controller.add(List.unmodifiable(_ubicaciones));
                  } catch (e) {
                    controller.addError(
                      'Error al obtener datos combinados: $e',
                    );
                  }
                }
              },
            )
            .subscribe();
    return controller.stream;
  }

  // Para lista completa
  @override
  Future<List<Ubicacion>> obtenerUbicacionesActuales() async {
    final response = await supabase
    .from('ubicaciones')
    .select(
      'latitud, longitud, conductor:conductor_id(id, nombre, modelo, color, matricula)',
    ); // Solo trae registros con activo = true
    
    if (response == null) {
      throw Exception('Error al obtener ubicaciones');
    }

    final data =  response as List<dynamic>;

    return data.map((item) {
      return Ubicacion(
        latitud:
            (item['latitud'] as num).toDouble(), // para soportar int o double
        longitud: (item['longitud'] as num).toDouble(),
        conductor: Conductor(
          idConductor: item['conductor']['id'] as String,
          nombreConductor: item['conductor']['nombre'] as String,
          matricula: item['conductor']['matricula'] as String,
          modelovehiculo: item['conductor']['modelo'] as String,
          colorVhiculo: item['conductor']['color'] as String,
        ),
      );
    }).toList();
  }
}
