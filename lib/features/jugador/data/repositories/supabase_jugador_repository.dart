import '../../domain/entities/resultado_actividad.dart';
import '../../domain/entities/jugador.dart';
import '../../domain/repositories/jugador_repository.dart';
import '../../domain/repositories/jugador_cloud_actions.dart';
import '../../domain/usecases/comprar_accesorio.dart';
import '../datasources/supabase_jugador_datasource.dart';

/// Repositorio remoto: Supabase es la fuente de verdad del progreso.
/// Solo se conserva una copia EN MEMORIA para pintar widgets sincronizados.
class SupabaseJugadorRepository
    implements JugadorRepository, JugadorCloudActions {
  SupabaseJugadorRepository(this.datasource);
  final SupabaseJugadorDataSource datasource;
  Jugador? _cache;

  @override
  Jugador? obtener() => _cache;

  @override
  void guardar(Jugador jugador) {
    throw UnsupportedError(
      'En modo Supabase use los casos de uso remotos asíncronos.',
    );
  }

  @override
  Future<void> cargar() async {
    await datasource.iniciarSesion();
    await actualizar();
  }

  Future<void> actualizar() async {
    final p = await datasource.perfil();
    if (p == null) {
      _cache = null;
      return;
    }
    final actividades = await datasource.actividades();
    final inventario = await datasource.inventario();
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
      datasource.leerProgresoJuego(juego);

  @override
  Future<void> guardarProgresoJuego(String juego, Map<String, dynamic> datos) =>
      datasource.guardarProgresoJuego(juego, datos);

  @override
  Future<void> registrar({
    required String nombre,
    required String personaje,
  }) async {
    await datasource.registrar(nombre: nombre, personaje: personaje);
    await actualizar();
  }

  @override
  Future<void> actualizarMascota(String personaje) async {
    await datasource.actualizarMascota(personaje);
    await actualizar();
  }

  @override
  Future<ResultadoActividad> completarActividad(
    String id, {
    int? puntaje,
  }) async {
    final datos = await datasource.completarActividad(id, puntaje: puntaje);
    final nueva = datos['newly_completed'];
    final premio = datos['reward'];
    if (nueva is! bool ||
        premio is! int ||
        premio < 0 ||
        datos['awarded'] != (premio > 0) ||
        (!nueva && premio > 0)) {
      throw const FormatException('Confirmación de actividad inválida');
    }
    await actualizar();
    return ResultadoActividad(
      nueva: nueva,
      premio: premio,
      yaCobrada: premio == 0 && (_cache?.cobro(id) ?? false),
    );
  }

  @override
  Future<ResultadoCompra> comprarAccesorio(String id) async {
    final estado = await datasource.comprar(id);
    await actualizar();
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
    final cambio = await datasource.equipar(id);
    await actualizar();
    return cambio;
  }
}
