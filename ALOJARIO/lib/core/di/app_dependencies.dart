import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/core/network/network_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/datasources/supabase_jugador_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';
import 'package:alojario/features/jugador/data/repositories/supabase_jugador_repository.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/trivia/data/datasources/preguntas_local_datasource.dart';
import 'package:alojario/features/trivia/data/repositories/preguntas_repository_impl.dart';
import 'package:alojario/features/trivia/domain/usecases/obtener_preguntas.dart';

/// Las credenciales públicas se inyectan al ejecutar la aplicación.
/// El arranque de la app exige un modo configurado explícitamente.
class AppDependencies {
  AppDependencies._();
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublicKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static bool get usarSupabase =>
      supabaseUrl.isNotEmpty && supabasePublicKey.isNotEmpty;
  static const demoPermitida = bool.fromEnvironment('ALOJARIO_DEMO');
  static Future<Supabase>? _sdk;
  static SupabaseJugadorDataSource? _datos;
  static Future<void>? _iniciando;
  static JugadorController? _control;
  static JugadorController get jugadorController =>
      _control ?? (throw StateError('Falta inicializar el perfil.'));

  static final obtenerPreguntas = ObtenerPreguntas(
    PreguntasRepositoryImpl(PreguntasLocalDataSource()),
  );

  static Future<void> iniciarAplicacion() async {
    if (_control != null) return;
    validarConfiguracion(
      url: supabaseUrl,
      clave: supabasePublicKey,
      demo: demoPermitida,
    );
    await inicializar();
  }

  static void validarConfiguracion({
    required String url,
    required String clave,
    required bool demo,
  }) {
    if (demo && url.isEmpty && clave.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (demo ||
        uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        !(uri.scheme == 'https' ||
            (uri.scheme == 'http' &&
                ['localhost', '127.0.0.1'].contains(uri.host))) ||
        clave.trim().isEmpty ||
        clave.startsWith('sb_secret_')) {
      throw AppException.configuracion;
    }
  }

  static Future<Supabase> _abrirSdk() async {
    try {
      return await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabasePublicKey,
      );
    } catch (_) {
      _sdk = null;
      throw AppException.conexion;
    }
  }

  static Future<void> inicializar() =>
      _iniciando ??= _crearControl().whenComplete(() => _iniciando = null);

  static Future<void> _crearControl() async {
    final JugadorController nuevo;
    if (usarSupabase) {
      final sdk = await NetworkConfig.esperar(_sdk ??= _abrirSdk());
      _datos ??= SupabaseJugadorDataSource(sdk.client);
      nuevo = JugadorController(SupabaseJugadorRepository(_datos!));
    } else {
      nuevo = JugadorController(
        JugadorRepositoryImpl(JugadorMemoryDataSource()),
      );
    }
    try {
      await nuevo.recargar();
    } catch (_) {
      nuevo.dispose();
      rethrow;
    }
    _control?.dispose();
    _control = nuevo;
  }
}
