import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../logic/upload_provider.dart';

/// Card que muestra el estado de la operación con color dinámico.
///
/// Cambia de color e icono según [statusType]:
/// - `success` → verde con check
/// - `error` → rojo con error
/// - `info` → azul con info
class StatusCard extends StatelessWidget {
  final String message;
  final StatusType statusType;

  const StatusCard({
    super.key,
    required this.message,
    required this.statusType,
  });

  @override
  Widget build(BuildContext context) {
    if (statusType == StatusType.idle || message.isEmpty) {
      return const SizedBox.shrink();
    }

    final (color, icon) = _styleFor(statusType);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(message),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(80), width: 1.2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  (Color, IconData) _styleFor(StatusType type) {
    return switch (type) {
      StatusType.success => (AppTheme.success, Icons.check_circle_rounded),
      StatusType.error => (AppTheme.error, Icons.error_rounded),
      StatusType.info => (AppTheme.info, Icons.info_rounded),
      StatusType.idle => (Colors.grey, Icons.info_outline),
    };
  }
}
