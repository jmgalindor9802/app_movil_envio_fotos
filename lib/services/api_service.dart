import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/constants.dart';
import '../core/logger.dart';

// ─── Excepciones tipadas ───

/// El servidor no fue encontrado (IP o puerto incorrectos).
class ServerNotFoundException implements Exception {
  final String message;
  const ServerNotFoundException([this.message = AppConstants.serverNotFound]);

  @override
  String toString() => message;
}

/// Error de red (sin conexión Wi-Fi o Internet).
class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = AppConstants.networkError]);

  @override
  String toString() => message;
}

/// Error devuelto por el servidor (status code >= 500).
class ServerErrorException implements Exception {
  final int statusCode;
  final String message;

  const ServerErrorException(this.statusCode, [String? message])
      : message = message ?? '${AppConstants.serverError}: código $statusCode';

  @override
  String toString() => message;
}

// ─── Servicio de API ───

/// Servicio encargado de la comunicación HTTP con el servidor.
class ApiService {
  static const String _tag = 'ApiService';

  /// Envía una foto al servidor indicado.
  ///
  /// [serverAddress] debe tener formato `IP:Puerto` (ej: `192.168.1.15:5000`).
  /// [filePath] es la ruta local de la imagen capturada.
  ///
  /// Lanza:
  /// - [ServerNotFoundException] si no se puede conectar al servidor.
  /// - [NetworkException] si hay un problema de red/Wi-Fi.
  /// - [ServerErrorException] si el servidor devuelve un código >= 500.
  Future<void> uploadPhoto({
    required String serverAddress,
    required String filePath,
  }) async {
    final uri = Uri.parse(
      'http://$serverAddress${AppConstants.uploadEndpoint}',
    );

    AppLogger.info('Iniciando upload a $uri', tag: _tag);

    try {
      final request = http.MultipartRequest('POST', uri);
      request.files.add(
        await http.MultipartFile.fromPath('image', filePath),
      );

      final http.StreamedResponse response = await request
          .send()
          .timeout(AppConstants.networkTimeout);

      AppLogger.info(
        'Respuesta recibida: status ${response.statusCode}',
        tag: _tag,
      );

      if (response.statusCode >= 500) {
        throw ServerErrorException(response.statusCode);
      }

      if (response.statusCode != 200) {
        throw ServerErrorException(
          response.statusCode,
          'Respuesta inesperada del servidor: código ${response.statusCode}',
        );
      }

      AppLogger.info('Upload exitoso', tag: _tag);
    } on SocketException catch (e) {
      AppLogger.error('SocketException', tag: _tag, error: e);
      throw const ServerNotFoundException();
    } on TimeoutException catch (e) {
      AppLogger.error('Timeout al conectar', tag: _tag, error: e);
      throw const ServerNotFoundException(
        'Tiempo de espera agotado.\nEl servidor no respondió a tiempo.',
      );
    } on http.ClientException catch (e) {
      AppLogger.error('ClientException', tag: _tag, error: e);
      throw const NetworkException();
    } on ServerErrorException {
      rethrow;
    } catch (e, st) {
      AppLogger.error('Error inesperado', tag: _tag, error: e, stackTrace: st);
      rethrow;
    }
  }
}
