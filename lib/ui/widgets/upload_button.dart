import 'package:flutter/material.dart';

/// Botón principal con estado de carga animado.
///
/// Muestra un [CircularProgressIndicator] cuando [isLoading] es `true`,
/// y un icono de cámara en estado normal.
class UploadButton extends StatelessWidget {
  final bool isLoading;
  final VoidCallback? onPressed;

  const UploadButton({
    super.key,
    required this.isLoading,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 56,
      child: FilledButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.camera_alt_rounded, size: 26),
        label: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            isLoading ? 'Enviando...' : 'Tomar Foto y Enviar',
            key: ValueKey(isLoading),
          ),
        ),
      ),
    );
  }
}
