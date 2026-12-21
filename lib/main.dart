import 'package:flutter/material.dart';
import 'core/di/app_dependencies.dart';
import 'core/network/sesion_juego.dart';
import 'features/onboarding/presentation/pages/acceso_juego.dart';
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
    this.sesion,
  });
  final Future<void> Function() inicializar;
  final SesionJuego? sesion;
  @override
  Widget build(BuildContext context) {
    final acceso = sesion ?? AppDependencies.sesion;
    return ValueListenableBuilder<EstadoAcceso>(
      valueListenable: acceso,
      builder: (context, estado, _) {
        final abierto = estado == EstadoAcceso.abierto;
        return MaterialApp(
          // Reemplazar el navegador completo descarta rutas, diálogos y avisos privados.
          key: ValueKey((acceso.generacion, abierto)),
          title: 'ALOJARIO',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: abierto
              ? SplashPage(inicializar: inicializar)
              : AccesoJuegoPage(sesion: acceso),
        );
      },
    );
  }
}
