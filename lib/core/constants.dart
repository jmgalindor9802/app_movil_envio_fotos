/// Constantes globales de la aplicación.
class AppConstants {
  AppConstants._();

  // ─── Red ───
  static const String uploadEndpoint = '/upload';
  static const Duration networkTimeout = Duration(seconds: 15);

  // ─── Validación ───
  /// Patrón para validar IP:Puerto → xxx.xxx.xxx.xxx:xxxx
  /// Cada octeto: 0-255. Puerto: 1-65535.
  static final RegExp ipPortPattern = RegExp(
    r'^((25[0-5]|2[0-4]\d|[01]?\d\d?)\.){3}'
    r'(25[0-5]|2[0-4]\d|[01]?\d\d?)'
    r':\d{1,5}$',
  );

  /// Valida que [value] tenga el formato IP:Puerto correcto.
  static bool isValidIpPort(String value) {
    if (!ipPortPattern.hasMatch(value)) return false;

    // Validar que el puerto esté en rango válido (1-65535)
    final port = int.tryParse(value.split(':').last);
    return port != null && port >= 1 && port <= 65535;
  }

  // ─── Mensajes de UI ───
  static const String ipHint = '192.168.1.15:5000';
  static const String ipLabel = 'Dirección del servidor';
  static const String ipValidationError =
      'Formato inválido. Usa: xxx.xxx.xxx.xxx:xxxx';
  static const String noPhotoError = 'Debes tomar una foto primero.';
  static const String captureCancelled = 'Captura cancelada por el usuario.';
  static const String sendingPhoto = 'Enviando foto al servidor...';
  static const String photoSentSuccess = 'Foto enviada correctamente';
  static const String serverNotFound =
      'Servidor no encontrado.\nVerifica la IP, el puerto y que esté encendido.';
  static const String networkError =
      'Error de red.\nVerifica tu conexión Wi-Fi.';
  static const String serverError = 'Error del servidor';
  static const String unexpectedError = 'Error inesperado';
}
