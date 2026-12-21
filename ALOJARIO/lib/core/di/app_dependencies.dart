import 'package:alojario/features/catalogo/domain/catalogo.dart';
import 'package:flutter/foundation.dart';
import 'package:alojario/features/explorar/domain/entities/barrio.dart';
import '../config/configuracion_juego.dart';

import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/core/network/network_config.dart';
import 'package:alojario/core/network/sesion_juego.dart';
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
  static bool get usarSupabase => ConfiguracionJuego.usarSupabase;
  static Future<Supabase>? _sdk;
  static SupabaseJugadorDataSource? _datos;
  static Future<void>? _iniciando;
  static JugadorController? _control;
  static final sesion = SesionJuego(() {
    _datos = null;
    _control?.dispose();
    _control = null;
    _iniciando = null;
  });
  static JugadorController get jugadorController =>
      _control ?? (throw StateError('Falta inicializar el perfil.'));

  static Catalogo get catalogo => jugadorController.catalogo;
  static Future<Uint8List> descargarFoto(Barrio barrio) async {
    final datos = _datos;
    if (datos == null) throw AppException.sesion;
    return NetworkConfig.esperar(datos.descargarFoto(barrio));
  }

  static ObtenerPreguntas get obtenerPreguntas => ObtenerPreguntas(
    PreguntasRepositoryImpl(PreguntasLocalDataSource(catalogo.clasica)),
  );

  static Future<void> iniciarAplicacion() async {
    if (_control != null) return;
    ConfiguracionJuego.validar(
      url: ConfiguracionJuego.supabaseUrl,
      clave: ConfiguracionJuego.supabasePublicKey,
      demo: ConfiguracionJuego.demoPermitida,
    );
    await inicializar();
  }

  static Future<Supabase> _abrirSdk() async {
    try {
      return await Supabase.initialize(
        url: ConfiguracionJuego.supabaseUrl,
        publishableKey: ConfiguracionJuego.supabasePublicKey,
        authOptions: const FlutterAuthClientOptions(detectSessionInUri: false),
      );
    } catch (_) {
      _sdk = null;
      throw AppException.conexion;
    }
  }

  static Future<void> inicializar() {
    final acceso = sesion.generacion;
    return _iniciando ??= _crearControl(acceso).whenComplete(() {
      if (acceso == sesion.generacion) _iniciando = null;
    });
  }

  static Future<void> _crearControl(int acceso) async {
    final JugadorController nuevo;
    if (usarSupabase) {
      final sdk = await NetworkConfig.esperar(_sdk ??= _abrirSdk());
      sesion.observar(sdk.client.auth);
      await sesion.preparar();
      sesion.usuario(acceso);
      _datos ??= SupabaseJugadorDataSource(sdk.client, sesion);
      nuevo = JugadorController(SupabaseJugadorRepository(_datos!));
    } else {
      if (kReleaseMode) throw AppException.configuracion;
      nuevo = JugadorController(
        JugadorRepositoryImpl(JugadorMemoryDataSource()),
      );
    }
    try {
      await nuevo.recargar();
      if (usarSupabase) sesion.usuario(acceso);
    } catch (_) {
      nuevo.dispose();
      rethrow;
    }
    _control?.dispose();
    _control = nuevo;
  }
}
