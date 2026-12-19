import 'package:supabase_flutter/supabase_flutter.dart';

/// Las consultas utilizan auth.uid() y políticas RLS de PostgreSQL.
/// No se envían claves secretas de servicio a la aplicación móvil.
class SupabaseJugadorDataSource {
  SupabaseJugadorDataSource(this.client);
  final SupabaseClient client;

  String get usuarioId {
    final id = client.auth.currentUser?.id;
    if (id == null) throw StateError('No hay sesión en Supabase.');
    return id;
  }

  Future<void> iniciarSesion() async {
    if (client.auth.currentUser == null) {
      await client.auth.signInAnonymously();
    }
    usuarioId; // Asegura que la sesión exista.
  }

  Future<Map<String, dynamic>?> perfil() async {
    final datos = await client
        .from('player_profiles')
        .select()
        .eq('user_id', usuarioId)
        .maybeSingle();
    return datos == null ? null : Map<String, dynamic>.from(datos);
  }

  Future<List<Map<String, dynamic>>> actividades() async {
    final datos = await client
        .from('player_activities')
        .select('activity_id, reward_amount')
        .eq('user_id', usuarioId);
    return List<Map<String, dynamic>>.from(datos);
  }

  Future<List<Map<String, dynamic>>> inventario() async {
    final datos = await client
        .from('player_inventory')
        .select('accessory_id')
        .eq('user_id', usuarioId);
    return List<Map<String, dynamic>>.from(datos);
  }

  Future<Map<String, dynamic>?> leerProgresoJuego(String juego) async {
    final datos = await client
        .from('player_game_progress')
        .select('progress')
        .eq('user_id', usuarioId)
        .eq('game_id', juego)
        .maybeSingle();
    if (datos == null) return null;
    return Map<String, dynamic>.from(datos['progress'] as Map);
  }

  Future<void> guardarProgresoJuego(
    String juego,
    Map<String, dynamic> datos,
  ) async {
    await client.rpc(
      'alojario_save_game_progress',
      params: {'p_game_id': juego, 'p_progress': datos},
    );
  }

  Future<void> registrar({
    required String nombre,
    required String personaje,
  }) async {
    await client.rpc(
      'alojario_register_player',
      params: {'p_name': nombre, 'p_mascot': personaje},
    );
  }

  Future<void> actualizarMascota(String personaje) async {
    await client.rpc('alojario_update_mascot', params: {'p_mascot': personaje});
  }

  Future<Map<String, dynamic>> completarActividad(
    String id, {
    int? puntaje,
  }) async {
    final datos = await client.rpc(
      'alojario_complete_activity',
      params: {'p_activity_id': id, 'p_score': puntaje},
    );
    return Map<String, dynamic>.from(datos as Map);
  }

  Future<String> comprar(String id) async {
    final estado = await client.rpc(
      'alojario_purchase_accessory',
      params: {'p_accessory_id': id},
    );
    return estado.toString();
  }

  Future<bool> equipar(String id) async {
    final r = await client.rpc(
      'alojario_equip_accessory',
      params: {'p_accessory_id': id},
    );
    return r == true;
  }
}
