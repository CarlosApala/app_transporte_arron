import 'package:supabase_flutter/supabase_flutter.dart';

abstract class EnviarUbicacionRemoteDataSource {
  /// Envía la ubicación del conductor a Supabase
  Future<void> enviarUbicacion({
    required double latitud,
    required double longitud,
    required String idConductor, // si tu tabla necesita saber quién actualiza
  });
}

class EnviarUbicacionRemoteDataSourceImpl
    implements EnviarUbicacionRemoteDataSource {
  final SupabaseClient supabase;

  EnviarUbicacionRemoteDataSourceImpl(this.supabase);

  @override
  Future<void> enviarUbicacion({
    required double latitud,
    required double longitud,
    required String idConductor,
  }) async {
    try {
      // Verificar si ya existe un registro
      final existing =
          await supabase
              .from('ubicaciones')
              .select('id')
              .eq('conductor_id', idConductor)
              .maybeSingle();

      if (existing != null) {
        // Si existe, actualizamos
        await supabase
            .from('ubicaciones')
            .update({
              'latitud': latitud,
              'longitud': longitud,
              'ultima_actualizacion': DateTime.now().toIso8601String(),
            })
            .eq('conductor_id', idConductor);
      } else {
        // Si no existe, insertamos
        await supabase.from('ubicaciones').insert({
          'conductor_id': idConductor,
          'latitud': latitud,
          'longitud': longitud,
          'ultima_actualizacion': DateTime.now().toIso8601String(),
        });
      }
    } catch (e) {
      throw Exception('Error al enviar ubicación: $e');
    }
  }
}
