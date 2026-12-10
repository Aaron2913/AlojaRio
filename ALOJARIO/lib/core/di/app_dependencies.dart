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
/// Si no se indican, se activa explícitamente el modo DEMO local.
class AppDependencies {
  AppDependencies._();
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublicKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static bool get usarSupabase =>
      supabaseUrl.isNotEmpty && supabasePublicKey.isNotEmpty;
  static String? errorInicializacion;
  static late final JugadorController jugadorController;

  static final obtenerPreguntas = ObtenerPreguntas(
    PreguntasRepositoryImpl(PreguntasLocalDataSource()),
  );

  static Future<void> inicializar() async {
    try {
      if (usarSupabase) {
        await Supabase.initialize(
          url: supabaseUrl,
          anonKey: supabasePublicKey,
        );
        final remote = SupabaseJugadorRepository(
          SupabaseJugadorDataSource(Supabase.instance.client),
        );
        await remote.cargar();
        jugadorController = JugadorController(remote);
      } else {
        final local = JugadorMemoryDataSource();
        await local.cargar();
        jugadorController = JugadorController(JugadorRepositoryImpl(local));
      }
      jugadorController.recargar();
    } catch (e) {
      // NO cambiamos silenciosamente a almacenamiento local con fallos de red:
      // evita que el niño crea que su progreso se ha guardado en Supabase.
      errorInicializacion = e.toString();
    }
  }
}
