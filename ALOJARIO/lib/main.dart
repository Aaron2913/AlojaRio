import 'package:flutter/material.dart';
import 'core/di/app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/pages/splash_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlojarioApp());
}

class AlojarioApp extends StatelessWidget {
  const AlojarioApp({
    super.key,
    this.inicializar = AppDependencies.iniciarAplicacion,
  });
  final Future<void> Function() inicializar;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ALOJARIO',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: SplashPage(inicializar: inicializar),
  );
}
