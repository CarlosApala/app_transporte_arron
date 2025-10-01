import 'package:app_transporte/features/func_principal/presentation/component/dialog_utils.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:permission_handler/permission_handler.dart';


class LocationService {
  /// Solicita permisos de ubicación y devuelve true si están concedidos
  static Future<bool> checkPermissions(BuildContext context) async {
    final serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      _showDialog(
        context,
        title: 'Servicios de ubicación desactivados',
        message: 'Activa los servicios de ubicación desde los ajustes del dispositivo.',
      );
      return false;
    }

    var permission = await geo.Geolocator.checkPermission();

    if (permission == geo.LocationPermission.denied) {
      permission = await geo.Geolocator.requestPermission();
      if (permission == geo.LocationPermission.denied) {
        _showDialog(
          context,
          title: 'Permiso denegado',
          message: 'El permiso de ubicación es necesario para continuar.',
        );
        return false;
      }
    }

    if (permission == geo.LocationPermission.deniedForever) {
      _showDialog(
        context,
        title: 'Permiso permanentemente denegado',
        message:
            'La aplicación necesita acceso a la ubicación para funcionar correctamente. '
            'Por favor habilita los permisos en la configuración.',
        onConfirm: () async {
          await openAppSettings();
        },
        onCancel: () {},
      );
      return false;
    }

    return true;
  }

  /// Obtiene la ubicación actual del dispositivo
  static Future<geo.Position> getCurrentLocation() async {
    return await geo.Geolocator.getCurrentPosition(
      desiredAccuracy: geo.LocationAccuracy.high,
    );
  }

  /// Usa el diseño de diálogo personalizado
  static void _showDialog(
    BuildContext context, {
    required String title,
    required String message,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    DialogUtils.showCustomDialog(
      context: context,
      title: title,
      message: message,
      onConfirm: onConfirm,
      onCancel: onCancel,
    );
  }
}
