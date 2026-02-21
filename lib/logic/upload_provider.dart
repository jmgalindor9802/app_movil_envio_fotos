import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/constants.dart';
import '../core/logger.dart';
import '../services/api_service.dart';

/// Tipos de estado para la UI.
enum StatusType { idle, info, success, error }

/// Controlador de estado para la pantalla de envío de fotos.
///
/// Orquesta: validación → permisos → cámara → API → feedback.
class UploadProvider extends ChangeNotifier {
  static const String _tag = 'UploadProvider';

  final ApiService _apiService;
  final ImagePicker _picker;

  UploadProvider({
    ApiService? apiService,
    ImagePicker? imagePicker,
  })  : _apiService = apiService ?? ApiService(),
        _picker = imagePicker ?? ImagePicker();

  // ─── Estado ───
  bool _isLoading = false;
  String _statusMessage = '';
  StatusType _statusType = StatusType.idle;

  bool get isLoading => _isLoading;
  String get statusMessage => _statusMessage;
  StatusType get statusType => _statusType;

  // ─── Validación ───

  /// Valida el formato del campo IP:Puerto.
  /// Devuelve `null` si es válido, o un mensaje de error si no lo es.
  String? validateIp(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ingresa la dirección IP y puerto.';
    }
    if (!AppConstants.isValidIpPort(value.trim())) {
      return AppConstants.ipValidationError;
    }
    return null;
  }

  // ─── Flujo principal ───

  /// Ejecuta el flujo completo: permisos → cámara → validar → enviar.
  Future<void> takePhotoAndUpload(String serverAddress) async {
    // 1. Validar IP
    final ipError = validateIp(serverAddress);
    if (ipError != null) {
      _setStatus(ipError, StatusType.error);
      return;
    }

    // 2. Verificar permisos de cámara
    final cameraGranted = await _requestCameraPermission();
    if (!cameraGranted) {
      _setStatus(
        'Permiso de cámara denegado.\nHabilítalo en Configuración.',
        StatusType.error,
      );
      return;
    }

    // 3. Capturar foto
    final XFile? photo;
    try {
      photo = await _picker.pickImage(source: ImageSource.camera);
    } catch (e) {
      AppLogger.error('Error al abrir cámara', tag: _tag, error: e);
      _setStatus('No se pudo abrir la cámara.', StatusType.error);
      return;
    }

    if (photo == null) {
      _setStatus(AppConstants.captureCancelled, StatusType.info);
      return;
    }

    // 4. Enviar foto
    _setStatus(AppConstants.sendingPhoto, StatusType.info, loading: true);

    try {
      await _apiService.uploadPhoto(
        serverAddress: serverAddress.trim(),
        filePath: photo.path,
      );

      _setStatus(AppConstants.photoSentSuccess, StatusType.success);
      AppLogger.info('Flujo completado con éxito', tag: _tag);
    } on ServerNotFoundException catch (e) {
      _setStatus(e.message, StatusType.error);
    } on NetworkException catch (e) {
      _setStatus(e.message, StatusType.error);
    } on ServerErrorException catch (e) {
      _setStatus(e.message, StatusType.error);
    } catch (e, st) {
      AppLogger.error('Error inesperado', tag: _tag, error: e, stackTrace: st);
      _setStatus('${AppConstants.unexpectedError}: $e', StatusType.error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ─── Helpers ───

  Future<bool> _requestCameraPermission() async {
    AppLogger.info('Solicitando permiso de cámara', tag: _tag);

    final status = await Permission.camera.request();

    if (status.isGranted) {
      AppLogger.info('Permiso de cámara concedido', tag: _tag);
      return true;
    }

    if (status.isPermanentlyDenied) {
      AppLogger.warning('Permiso de cámara denegado permanentemente', tag: _tag);
      // El usuario deberá habilitarlo manualmente en Configuración.
      await openAppSettings();
    }

    return false;
  }

  void _setStatus(String message, StatusType type, {bool loading = false}) {
    _statusMessage = message;
    _statusType = type;
    _isLoading = loading;
    notifyListeners();
  }
}
