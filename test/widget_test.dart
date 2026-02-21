import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_movil_envio_fotos/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const EliteFlowerApp());

    // Verifica que la AppBar muestra el título correcto.
    expect(find.text('Elite Flower'), findsOneWidget);

    // Verifica que el botón de acción está presente.
    expect(find.text('Tomar Foto y Enviar'), findsOneWidget);

    // Verifica que el campo de IP está presente.
    expect(find.byType(TextFormField), findsOneWidget);
  });
}
