import 'dart:developer' as developer;

/// Sistema de logging centralizado para depuración.
///
/// Uso:
/// ```dart
/// AppLogger.info('Foto enviada', tag: 'ApiService');
/// AppLogger.error('Conexión fallida', error: e, tag: 'ApiService');
/// ```
class AppLogger {
  AppLogger._();

  static const String _defaultTag = 'EliteFlower';

  /// Log informativo.
  static void info(String message, {String tag = _defaultTag}) {
    developer.log(
      '✅ $message',
      name: tag,
      time: DateTime.now(),
    );
  }

  /// Log de advertencia.
  static void warning(String message, {String tag = _defaultTag}) {
    developer.log(
      '⚠️ $message',
      name: tag,
      time: DateTime.now(),
    );
  }

  /// Log de error con excepción opcional.
  static void error(
    String message, {
    String tag = _defaultTag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      '❌ $message',
      name: tag,
      time: DateTime.now(),
      error: error,
      stackTrace: stackTrace,
    );
  }
}
