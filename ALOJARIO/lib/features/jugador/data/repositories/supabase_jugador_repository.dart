import '../../domain/entities/resultado_actividad.dart';
import '../../domain/entities/jugador.dart';
import '../../domain/repositories/jugador_repository.dart';
import 'package:alojario/core/network/network_config.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../domain/usecases/comprar_accesorio.dart';
import '../datasources/supabase_jugador_datasource.dart';

/// Repositorio remoto: Supabase es la fuente de verdad del progreso.
/// Solo se conserva una copia EN MEMORIA para pintar widgets sincronizados.
class SupabaseJugadorRepository implements JugadorRepository {
  SupabaseJugadorRepository(
    this.datasource, {
    this.limite = NetworkConfig.timeout,
  });
  final Duration limite;
  @override
  bool get enNube => true;
  final SupabaseJugadorDataSource datasource;
  Jugador? _cache;

  @override
  Jugador? obtener() => _cache;

  Future<T> _peticion<T>(Future<T> Function() enviar) async {
    try {
      return await NetworkConfig.esperar(enviar(), limite: limite);
    } on AppException {
      rethrow;
    } on AuthException {
      throw AppException.sesion;
    } on PostgrestException catch (error) {
      if (error.code == 'PGRST301' || error.code == 'PGRST303') {
        throw AppException.sesion;
      }
      throw const AppException(
        'El servidor no pudo completar la operación. Revisa tu progreso e inténtalo de nuevo.',
      );
    } on FormatException {
      rethrow;
    } on Exception {
      throw AppException.conexion;
    }
  }

  // Separar la confirmación de una escritura de la lectura del perfil.
  Future<void> _despuesDeEscribir() async {
    try {
      await actualizar(exigirPerfil: true);
    } catch (_) {
      throw AppException.actualizar;
    }
  }

  @override
  Future<void> cargar() async {
    await _peticion(datasource.iniciarSesion);
    await actualizar();
  }

  Future<void> actualizar({bool exigirPerfil = false}) async {
    final p = await _peticion(datasource.perfil);
    if (p == null) {
      if (exigirPerfil || _cache != null) throw AppException.sesion;
      _cache = null;
      return;
    }
    final [actividades, inventario] = await _peticion(
      () => Future.wait([datasource.actividades(), datasource.inventario()]),
    );
    final completadas = actividades
        .map((a) => a['activity_id'].toString())
        .toList();
    final premiadas = actividades
        .where((a) => (a['reward_amount'] as num? ?? 0) > 0)
        .map((a) => a['activity_id'].toString())
        .toList();
    _cache = Jugador(
      nombre: p['display_name'] as String? ?? '',
      personaje: p['mascot'] as String? ?? 'Goti',
      ultimoPuntaje: (p['last_score'] as num?)?.toInt() ?? -1,
      mejorPuntaje: (p['best_score'] as num?)?.toInt() ?? -1,
      misionCompletada: p['mission_completed'] == true,
      gotitas: (p['drop_balance'] as num?)?.toInt() ?? 0,
      puntosLiga: (p['league_points'] as num?)?.toInt() ?? 0,
      estrellas: (p['stars'] as num?)?.toInt() ?? 0,
      accesorioEquipado: p['equipped_accessory'] as String?,
      accesorioEspalda: p['equipped_back'] as String?,
      recompensasCobradas: premiadas,
      accesorios: inventario.map((a) => a['accessory_id'].toString()).toList(),
      retosCompletados: completadas,
    );
  }

  @override
  Future<Map<String, dynamic>?> leerProgresoJuego(String juego) =>
      _peticion(() => datasource.leerProgresoJuego(juego));

  @override
  Future<void> guardarProgresoJuego(String juego, Map<String, dynamic> datos) =>
      _peticion(() => datasource.guardarProgresoJuego(juego, datos));

  @override
  Future<void> registrar({
    required String nombre,
    required String personaje,
  }) async {
    await _peticion(
      () => datasource.registrar(nombre: nombre, personaje: personaje),
    );
    await _despuesDeEscribir();
  }

  @override
  Future<void> actualizarMascota(String personaje) async {
    await _peticion(() => datasource.actualizarMascota(personaje));
    await _despuesDeEscribir();
  }

  @override
  Future<ResultadoActividad> completarActividad(
    String id, {
    int? puntaje,
    int premioLocal = 0,
  }) async {
    final datos = await _peticion(
      () => datasource.completarActividad(id, puntaje: puntaje),
    );
    final nueva = datos['newly_completed'];
    final premio = datos['reward'];
    if (nueva is! bool ||
        premio is! int ||
        premio < 0 ||
        datos['awarded'] != (premio > 0) ||
        (!nueva && premio > 0)) {
      throw const FormatException('Confirmación de actividad inválida');
    }
    await _despuesDeEscribir();
    return ResultadoActividad(
      nueva: nueva,
      premio: premio,
      yaCobrada: premio == 0 && (_cache?.cobro(id) ?? false),
    );
  }

  @override
  Future<ResultadoCompra> comprarAccesorio(String id) async {
    final estado = await _peticion(() => datasource.comprar(id));
    await _despuesDeEscribir();
    switch (estado) {
      case 'comprado':
        return ResultadoCompra.comprado;
      case 'ya_comprado':
        return ResultadoCompra.yaComprado;
      case 'saldo_insuficiente':
        return ResultadoCompra.saldoInsuficiente;
      default:
        return ResultadoCompra.invalido;
    }
  }

  @override
  Future<bool> equiparAccesorio(String id) async {
    final cambio = await _peticion(() => datasource.equipar(id));
    await _despuesDeEscribir();
    return cambio;
  }
}
