import 'package:alojario/core/network/errores_supabase.dart';
import 'dart:typed_data';

import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/core/network/sesion_juego.dart';
import 'package:alojario/features/explorar/data/fotos_barrios.dart';
import 'package:alojario/features/explorar/domain/entities/barrio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Las consultas utilizan auth.uid() y políticas RLS de PostgreSQL.
/// No se envían claves secretas de servicio a la aplicación móvil.
class SupabaseJugadorDataSource {
  SupabaseJugadorDataSource(this.client, this._sesion)
    : _acceso = _sesion.generacion;
  final SupabaseClient client;
  final SesionJuego _sesion;
  final int _acceso;

  String get usuarioId => _sesion.usuario(_acceso);
  Future<void> iniciarSesion() => _sesion.asegurar(_acceso);

  Future<T> _conSesion<T>(Future<T> Function() accion) async {
    final id = usuarioId;
    await iniciarSesion();
    if (usuarioId != id) throw AppException.sesion;
    try {
      final resultado = await accion();
      if (usuarioId != id) throw AppException.sesion;
      return resultado;
    } on Exception catch (error) {
      if (!ErroresSupabase.sesionInvalida(error)) rethrow;
      if (_acceso == _sesion.generacion) _sesion.bloquear();
      throw AppException.sesion;
    }
  }

  Future<Uint8List> descargarFoto(Barrio barrio) => _conSesion(
    () => FotosBarrios.descargar(
      barrio,
      client.storage.from(FotosBarrios.bucket).downloadStream,
    ),
  );

  Future<Map<String, dynamic>?> perfil() => _conSesion(() async {
    final datos = await client.rpc('alojario_player_state');
    if (datos == null) return null;
    if (datos is! Map<String, dynamic>) throw AppException.perfilInvalido;
    return datos;
  });

  Future<List<int>> guardarPasoMapa(String id, int paso, int revision) =>
      _conSesion(() async {
        final pasos = await client.rpc(
          'alojario_save_exploration',
          params: {'p_activity_id': id, 'p_step': paso, 'p_revision': revision},
        );
        if (pasos is! List || pasos.any((n) => n is! int)) {
          throw AppException.perfilInvalido;
        }
        return List<int>.from(pasos);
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
        final confirmado = await client.rpc(
          'alojario_save_checked_progress',
          params: {'p_game_id': juego, 'p_progress': datos},
        );
        if (confirmado != true) {
          throw const AppException(
            'No pudimos confirmar el avance en el servidor.',
          );
        }
      });

  Future<bool> cambiarApodo(String anterior, String nombre) => _conSesion(
    () async =>
        await client.rpc(
          'alojario_rename_player',
          params: {'p_previous': anterior, 'p_name': nombre},
        ) ==
        true,
  );

  Future<bool> quitar(String id) => _conSesion(
    () async =>
        await client.rpc(
          'alojario_unequip_accessory',
          params: {'p_accessory_id': id},
        ) ==
        true,
  );

  Future<Map<String, String>> partidasPendientes() => _conSesion(() async {
    final datos = await client.rpc('alojario_pending_games');
    if (datos is! Map<String, dynamic> ||
        datos.values.any((v) => v is! String || DateTime.tryParse(v) == null)) {
      throw AppException.perfilInvalido;
    }
    // Se conserva la cadena original con sus microsegundos también en web.
    return Map<String, String>.from(datos);
  });

  Future<bool> descartarPartida(String id, String marca) => _conSesion(
    () async =>
        await client.rpc(
          'alojario_discard_progress',
          params: {'p_game_id': id, 'p_updated_at': marca},
        ) ==
        true,
  );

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

  Future<Map<String, dynamic>> catalogo() => _conSesion(() async {
    final datos = await client.rpc('alojario_game_catalog');
    if (datos is! Map<String, dynamic>) throw AppException.catalogo;
    return datos;
  });

  Future<Map<String, dynamic>> liga() => _conSesion(() async {
    final datos = await client.rpc('alojario_league');
    if (datos is! Map<String, dynamic>) throw AppException.liga;
    return datos;
  });

  Future<String> comprar(String id, int precio) => _conSesion(() async {
    final estado = await client.rpc(
      'alojario_purchase_at_price',
      params: {'p_accessory_id': id, 'p_price': precio},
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
