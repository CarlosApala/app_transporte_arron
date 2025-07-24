import 'package:supabase_flutter/supabase_flutter.dart';

final supabase = Supabase.instance.client;

/// Guarda o actualiza la ubicación del usuario actual
Future<void> guardarUbicacion({
  required String conductorId,
  required double latitud,
  required double longitud,
    double? direccion, // nuevo parámetro opcional
}) async {
  final data = {
    'conductor_id': conductorId,
    'latitud': latitud,
    'longitud': longitud,
    'ultima_actualizacion': DateTime.now().toUtc().toIso8601String(),
  };

  if (direccion != null) {
    data['direccion'] = direccion;
  }

  // Usamos upsert: si existe conductor_id actualiza, si no inserta
  final response = await supabase
      .from('ubicaciones')
      .upsert(data, onConflict: 'conductor_id');

  if (response.error != null) {
    throw Exception('Error al guardar ubicación: ${response.error!.message}');
  }
}
