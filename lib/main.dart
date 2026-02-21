import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'logic/upload_provider.dart';
import 'ui/screens/photo_upload_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EliteFlowerApp());
}

class EliteFlowerApp extends StatelessWidget {
  const EliteFlowerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UploadProvider(),
      child: MaterialApp(
        title: 'Elite Flower - Envío de Fotos',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const PhotoUploadScreen(),
      ),
    );
  }
}
