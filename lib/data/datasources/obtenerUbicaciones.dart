import 'package:app_transporte/data/datasources/guardarUbicacion.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UbicacionService {
  RealtimeChannel? _subscription;

  /// Obtiene todas las ubicaciones actuales
  Future<List<Map<String, dynamic>>> obtenerUbicaciones() async {
    final response = await supabase.from('ubicaciones').select();

    if (response == null) {
      throw Exception('Error al obtener ubicaciones');
    }

    return (response as List<dynamic>).cast<Map<String, dynamic>>();
  }

  /// Suscribirse a cambios en la tabla 'ubicaciones'
  void suscribirseUbicaciones(void Function(Map<String, dynamic> payload) onChange) {
    _subscription = supabase
        .channel('public:ubicaciones')
        .onPostgresChanges( 
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'ubicaciones',
          callback: (payload) {
            print('Cambio en ubicaciones: $payload');
            onChange(payload as Map<String, dynamic>);
          },
        )
        .subscribe();
  }

  /// Cancelar suscripción
  void cancelarSuscripcion() {
    if (_subscription != null) {
      supabase.removeChannel(_subscription!);
      _subscription = null;
    }
  }
}
