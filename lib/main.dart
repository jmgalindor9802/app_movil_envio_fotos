import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Envío de Fotos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B5E20),
        brightness: Brightness.light,
        useMaterial3: true,
      ),
      home: const PhotoUploadScreen(),
    );
  }
}

class PhotoUploadScreen extends StatefulWidget {
  const PhotoUploadScreen({super.key});

  @override
  State<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends State<PhotoUploadScreen> {
  final TextEditingController _ipController = TextEditingController(
    text: '192.168.1.15:5000',
  );
  final ImagePicker _picker = ImagePicker();

  String _status = '';
  bool _isLoading = false;

  Future<void> _takePhotoAndSend() async {
    // 1. Abrir la cámara nativa
    final XFile? photo = await _picker.pickImage(source: ImageSource.camera);

    if (photo == null) {
      setState(() => _status = 'Captura cancelada por el usuario.');
      return;
    }

    final String serverAddress = _ipController.text.trim();
    if (serverAddress.isEmpty) {
      setState(() => _status = 'Error: Ingresa la dirección IP y puerto.');
      return;
    }

    setState(() {
      _status = 'Enviando foto...';
      _isLoading = true;
    });

    try {
      // 2. Construir la petición MultipartRequest
      final uri = Uri.parse('http://$serverAddress/upload');
      final request = http.MultipartRequest('POST', uri);

      request.files.add(
        await http.MultipartFile.fromPath('image', photo.path),
      );

      // 3. Enviar la petición
      final http.StreamedResponse response = await request.send().timeout(
        const Duration(seconds: 15),
      );

      if (response.statusCode == 200) {
        setState(() => _status = '✅ Exitoso: Foto enviada correctamente.');
      } else {
        setState(
          () => _status =
              '⚠️ Error del servidor: Código ${response.statusCode}',
        );
      }
    } on SocketException {
      setState(
        () => _status =
            '❌ Error de red: No se pudo conectar al servidor.\n'
            'Verifica la IP, el puerto y que el servidor esté encendido.',
      );
    } on http.ClientException {
      setState(
        () => _status =
            '❌ Error de conexión: No se pudo alcanzar el servidor.',
      );
    } catch (e) {
      setState(() => _status = '❌ Error inesperado: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Envío de Fotos'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Campo de IP ---
              Text(
                'Dirección del servidor',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _ipController,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  hintText: '192.168.1.15:5000',
                  prefixIcon: const Icon(Icons.dns_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                ),
              ),

              const SizedBox(height: 32),

              // --- Botón principal ---
              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: _isLoading ? null : _takePhotoAndSend,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.camera_alt, size: 28),
                  label: Text(
                    _isLoading ? 'Enviando...' : 'Tomar Foto y Enviar',
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // --- Texto de estado ---
              if (_status.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _status,
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
