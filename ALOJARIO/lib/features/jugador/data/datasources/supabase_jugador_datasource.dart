import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/core/network/network_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Las consultas utilizan auth.uid() y políticas RLS de PostgreSQL.
/// No se envían claves secretas de servicio a la aplicación móvil.
class SupabaseJugadorDataSource {
  SupabaseJugadorDataSource(this.client);
  final SupabaseClient client;

  String? _identidad;
  Future<void>? _autenticando;

  String get usuarioId {
    final id = client.auth.currentSession?.user.id;
    if (id == null || id != _identidad) throw AppException.sesion;
    return id;
  }

  // Dos reintentos del arranque comparten la misma solicitud anónima.
  Future<void> iniciarSesion() =>
      _autenticando ??= _autenticar().whenComplete(() => _autenticando = null);

  Future<void> _autenticar() async {
    final sesion = client.auth.currentSession;
    if (sesion == null) {
      if (_identidad != null) throw AppException.sesion;
      await client.auth.signInAnonymously();
    } else {
      _identidad ??= sesion.user.id;
      if (sesion.isExpired) await client.auth.refreshSession();
    }
    _identidad ??= client.auth.currentSession?.user.id;
    usuarioId;
  }

  Future<T> _conSesion<T>(Future<T> Function() accion) async {
    final id = usuarioId;
    if (client.auth.currentSession!.isExpired) {
      await NetworkConfig.esperar(iniciarSesion());
    }
    if (usuarioId != id) throw AppException.sesion;
    final resultado = await accion();
    if (usuarioId != id) throw AppException.sesion;
    return resultado;
  }

  Future<Map<String, dynamic>?> perfil() => _conSesion(() async {
    final datos = await client
        .from('player_profiles')
        .select()
        .eq('user_id', usuarioId)
        .maybeSingle();
    return datos == null ? null : Map<String, dynamic>.from(datos);
  });

  Future<List<Map<String, dynamic>>> actividades() => _conSesion(() async {
    final datos = await client
        .from('player_activities')
        .select('activity_id, reward_amount')
        .eq('user_id', usuarioId);
    return List<Map<String, dynamic>>.from(datos);
  });

  Future<List<Map<String, dynamic>>> inventario() => _conSesion(() async {
    final datos = await client
        .from('player_inventory')
        .select('accessory_id')
        .eq('user_id', usuarioId);
    return List<Map<String, dynamic>>.from(datos);
  });

  Future<Map<String, dynamic>?> leerProgresoJuego(String juego) =>
      _conSesion(() async {
        final datos = await client
            .from('player_game_progress')
            .select('progress')
            .eq('user_id', usuarioId)
            .eq('game_id', juego)
            .maybeSingle();
        if (datos == null) return null;
        return Map<String, dynamic>.from(datos['progress'] as Map);
      });

  Future<void> guardarProgresoJuego(String juego, Map<String, dynamic> datos) =>
      _conSesion(() async {
        await client.rpc(
          'alojario_save_game_progress',
          params: {'p_game_id': juego, 'p_progress': datos},
        );
      });

  Future<void> registrar({required String nombre, required String personaje}) =>
      _conSesion(() async {
        await client.rpc(
          'alojario_register_player',
          params: {'p_name': nombre, 'p_mascot': personaje},
        );
      });

  Future<void> actualizarMascota(String personaje) => _conSesion(() async {
    await client.rpc('alojario_update_mascot', params: {'p_mascot': personaje});
  });

  Future<Map<String, dynamic>> completarActividad(String id, {int? puntaje}) =>
      _conSesion(() async {
        final datos = await client.rpc(
          'alojario_complete_activity',
          params: {'p_activity_id': id, 'p_score': puntaje},
        );
        return Map<String, dynamic>.from(datos as Map);
      });

  Future<String> comprar(String id) => _conSesion(() async {
    final estado = await client.rpc(
      'alojario_purchase_accessory',
      params: {'p_accessory_id': id},
    );
    return estado.toString();
  });

  Future<bool> equipar(String id) => _conSesion(() async {
    final r = await client.rpc(
      'alojario_equip_accessory',
      params: {'p_accessory_id': id},
    );
    return r == true;
  });
}
