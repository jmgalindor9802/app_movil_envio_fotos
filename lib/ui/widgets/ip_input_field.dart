import 'package:flutter/material.dart';

/// Campo de texto para ingresar la dirección IP:Puerto del servidor.
///
/// Incluye validación de formato en línea y estilo con bordes redondeados.
class IpInputField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final bool enabled;

  const IpInputField({
    super.key,
    required this.controller,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dirección del servidor',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: TextInputType.url,
          validator: validator,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: const InputDecoration(
            hintText: '192.168.1.15:5000',
            prefixIcon: Icon(Icons.dns_outlined),
          ),
        ),
      ],
    );
  }
}
