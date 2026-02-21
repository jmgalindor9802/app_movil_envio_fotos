import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logic/upload_provider.dart';
import '../widgets/ip_input_field.dart';
import '../widgets/status_card.dart';
import '../widgets/upload_button.dart';

/// Pantalla principal de envío de fotos.
///
/// Consume [UploadProvider] para separar la lógica de la UI.
class PhotoUploadScreen extends StatefulWidget {
  const PhotoUploadScreen({super.key});

  @override
  State<PhotoUploadScreen> createState() => _PhotoUploadScreenState();
}

class _PhotoUploadScreenState extends State<PhotoUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ipController = TextEditingController(text: '192.168.1.15:5000');

  @override
  void dispose() {
    _ipController.dispose();
    super.dispose();
  }

  void _onUploadPressed() {
    final provider = context.read<UploadProvider>();

    // Validar formulario visualmente
    if (!_formKey.currentState!.validate()) return;

    provider.takePhotoAndUpload(_ipController.text.trim()).then((_) {
      if (!mounted) return;
      _showSnackbar(provider.statusMessage, provider.statusType);
    });
  }

  void _showSnackbar(String message, StatusType type) {
    final color = switch (type) {
      StatusType.success => const Color(0xFF16A34A),
      StatusType.error => const Color(0xFFDC2626),
      StatusType.info => const Color(0xFF2563EB),
      StatusType.idle => Colors.grey,
    };

    final icon = switch (type) {
      StatusType.success => Icons.check_circle_rounded,
      StatusType.error => Icons.error_rounded,
      StatusType.info => Icons.info_rounded,
      StatusType.idle => Icons.info_outline,
    };

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: color,
          content: Row(
            children: [
              Icon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 4),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UploadProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.local_florist_rounded, size: 24),
            SizedBox(width: 10),
            Text('Elite Flower'),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ─── Header ───
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.primary.withAlpha(200),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.cloud_upload_rounded,
                        color: Colors.white,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Envío de Fotos',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Captura y envía fotos al servidor',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white70,
                            ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // ─── IP Input ───
                IpInputField(
                  controller: _ipController,
                  enabled: !provider.isLoading,
                  validator: provider.validateIp,
                ),

                const SizedBox(height: 28),

                // ─── Botón de acción ───
                UploadButton(
                  isLoading: provider.isLoading,
                  onPressed: _onUploadPressed,
                ),

                const SizedBox(height: 28),

                // ─── Estado ───
                StatusCard(
                  message: provider.statusMessage,
                  statusType: provider.statusType,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
