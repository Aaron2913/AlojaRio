import 'package:flutter/material.dart';
import 'core/di/app_dependencies.dart';
import 'core/theme/app_theme.dart';
import 'features/onboarding/presentation/pages/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppDependencies.inicializar();
  debugPrint('Supabase configurado: ${AppDependencies.usarSupabase}');

  debugPrint('Error: ${AppDependencies.errorInicializacion}');
  // En las ejecuciones normales no se permite confundir demo local con nube.
  // Sólo habilitarlo expresamente para pruebas sin Supabase.
  const demoPermitida = bool.fromEnvironment(
    'ALOJARIO_DEMO',
    defaultValue: false,
  );
  if (!demoPermitida &&
      AppDependencies.errorInicializacion == null &&
      !AppDependencies.jugadorController.conectadoANube) {
    AppDependencies.errorInicializacion =
        'Supabase no está configurado. Copia tu app_dependencies.dart '
        'del proyecto que ya guardaba datos o pasa --dart-define-from-file.';
  }
  debugPrint('ALOJARIO modo nube: ${AppDependencies.usarSupabase}');
  runApp(const AlojarioApp());
}

class AlojarioApp extends StatelessWidget {
  const AlojarioApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ALOJARIO',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: AppDependencies.errorInicializacion == null
        ? const SplashPage()
        : Scaffold(
            appBar: AppBar(title: const Text('Conexión no disponible')),
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_rounded, size: 76),
                    const SizedBox(height: 16),
                    const Text(
                      'No está activa la conexión a Supabase. Revisa la URL y clave pública de tu configuración y comprueba el inicio de sesión anónimo.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Reinicia la aplicación cuando la conexión funcione.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
  );
}
