import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class PermissionsHelper {
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.request();
    return status == PermissionStatus.granted;
  }

  static Future<bool> checkCameraPermission() async {
    final status = await Permission.camera.status;
    return status == PermissionStatus.granted;
  }

  static Future<bool> requestPhonePermission() async {
    final status = await Permission.phone.request();
    return status == PermissionStatus.granted;
  }

  static Future<bool> checkPhonePermission() async {
    final status = await Permission.phone.status;
    return status == PermissionStatus.granted;
  }

  static Future<void> showPermissionDialog(
    BuildContext context,
    String title,
    String message,
    VoidCallback onSettings,
  ) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onSettings();
            },
            child: const Text('Configuración'),
          ),
        ],
      ),
    );
  }

  static Future<void> openAppSettings() async {
    await openAppSettings();
  }

  static Future<bool> requestCameraPermissionWithDialog(
      BuildContext context) async {
    // Verificar estado actual
    final status = await Permission.camera.status;

    if (status == PermissionStatus.granted) {
      return true;
    }

    if (status == PermissionStatus.denied) {
      // Primera vez, solicitar permiso
      final result = await Permission.camera.request();
      return result == PermissionStatus.granted;
    }

    if (status == PermissionStatus.permanentlyDenied) {
      // Mostrar diálogo para ir a configuración
      await showPermissionDialog(
        context,
        'Permiso de Cámara Requerido',
        'Para escanear códigos de barras, necesitas habilitar el acceso a la cámara en Configuración > Privacidad y Seguridad > Cámara > Tambo Admin.',
        () => openAppSettings(),
      );
      return false;
    }

    return false;
  }

  static Future<bool> handleCameraPermission(BuildContext context) async {
    bool hasPermission = await checkCameraPermission();

    if (!hasPermission) {
      hasPermission = await requestCameraPermission();

      if (!hasPermission) {
        await showPermissionDialog(
          context,
          'Permiso de cámara requerido',
          'Esta aplicación necesita acceso a la cámara para escanear códigos de barras. Por favor, habilita el permiso en la configuración.',
          () => openAppSettings(),
        );
        return false;
      }
    }

    return true;
  }

  static Future<bool> handlePhonePermission(BuildContext context) async {
    bool hasPermission = await checkPhonePermission();

    if (!hasPermission) {
      hasPermission = await requestPhonePermission();

      if (!hasPermission) {
        await showPermissionDialog(
          context,
          'Permiso de teléfono requerido',
          'Esta aplicación necesita acceso al teléfono para realizar llamadas. Por favor, habilita el permiso en la configuración.',
          () => openAppSettings(),
        );
        return false;
      }
    }

    return true;
  }
}
