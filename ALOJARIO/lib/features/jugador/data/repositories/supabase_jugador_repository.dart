import 'package:alojario/core/network/errores_supabase.dart';
import 'package:alojario/features/catalogo/domain/catalogo.dart';
import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:alojario/features/jugador/domain/entities/liga.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import '../../domain/entities/resultado_actividad.dart';
import '../../domain/entities/jugador.dart';
import '../../domain/repositories/jugador_repository.dart';
import 'package:alojario/core/network/network_config.dart';
import 'package:alojario/core/error/app_exception.dart';
import '../../domain/usecases/comprar_accesorio.dart';
import '../datasources/supabase_jugador_datasource.dart';
import '../models/perfil_supabase.dart';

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
  Catalogo? _catalogo;
  @override
  Catalogo get catalogo => _catalogo ?? (throw AppException.catalogo);

  @override
  Future<Liga> consultarLiga() async =>
      Liga.desdeServidor(await _peticion(datasource.liga));

  @override
  Jugador? obtener() => _cache;

  Future<T> _peticion<T>(
    Future<T> Function() enviar, {
    AppException? formatoInvalido,
  }) async {
    try {
      return await NetworkConfig.esperar(enviar(), limite: limite);
    } on AppException {
      rethrow;
    } on FormatException {
      if (formatoInvalido != null) throw formatoInvalido;
      rethrow;
    } on Exception catch (error) {
      throw ErroresSupabase.traducir(error);
    }
  }

  // Separar la confirmación de una escritura de la lectura del perfil.
  Future<void> _despuesDeEscribir(bool Function(Jugador) confirmado) async {
    try {
      _cache = await _leerPerfil(_catalogo, confirmado: confirmado);
    } on AppException catch (e) {
      if (e == AppException.sesion) rethrow;
      throw AppException.actualizar;
    } catch (_) {
      throw AppException.actualizar;
    }
  }

  @override
  Future<void> cargar() async {
    await _peticion(datasource.iniciarSesion);
    final edicion = CatalogoJuego.desdeServidor(
      await _peticion(
        datasource.catalogo,
        formatoInvalido: AppException.catalogo,
      ),
    );
    final perfil = await _leerPerfil(edicion);
    // Publicar ambas lecturas juntas. Si una falla, se conserva el último par válido.
    _catalogo = edicion;
    _cache = perfil;
  }

  Future<Jugador?> _leerPerfil(
    Catalogo? edicion, {
    bool Function(Jugador)? confirmado,
  }) async {
    final p = await _peticion(
      datasource.perfil,
      formatoInvalido: AppException.perfilInvalido,
    );
    if (p == null) {
      if (confirmado != null || _cache != null) throw AppException.sesion;
      return null;
    }
    final perfil = leerPerfilSupabase(p, edicion);
    if (confirmado != null && !confirmado(perfil)) {
      throw AppException.actualizar;
    }
    return perfil;
  }

  @override
  Future<void> guardarPasoMapa(String actividad, int paso) async {
    final perfil = _cache;
    if (perfil == null) throw AppException.sesion;
    final pasos = await _peticion(
      () => datasource.guardarPasoMapa(actividad, paso, catalogo.revision),
    );
    catalogo.validarPasos(actividad, pasos);
    if (!pasos.contains(paso) ||
        !(perfil.pasosMapa[actividad] ?? const <int>[]).every(pasos.contains)) {
      throw AppException.perfilInvalido;
    }
    _cache = perfil.conPasos(actividad, pasos);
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
    await _despuesDeEscribir(
      (j) => j.nombre == nombre && j.personaje == personaje,
    );
  }

  @override
  Future<void> actualizarMascota(String personaje) async {
    await _peticion(() => datasource.actualizarMascota(personaje));
    await _despuesDeEscribir((j) => j.personaje == personaje);
  }

  @override
  Future<void> cambiarApodo(String anterior, String nombre) async {
    final ok = await _peticion(() => datasource.cambiarApodo(anterior, nombre));
    if (!ok) throw AppException.cambioPendiente;
    await _despuesDeEscribir((j) => j.nombre == nombre);
  }

  @override
  Future<Map<String, String>> partidasPendientes() =>
      _peticion(datasource.partidasPendientes);

  @override
  Future<void> descartarPartida(String id, String marca) async {
    final ok = await _peticion(() => datasource.descartarPartida(id, marca));
    if (!ok) throw AppException.cambioPendiente;
    await _despuesDeEscribir((j) => !j.pasosMapa.containsKey(id));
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
        premio > 100 ||
        datos['awarded'] != (premio > 0) ||
        (!nueva && premio > 0)) {
      throw const FormatException('Confirmación de actividad inválida');
    }
    final clave = ProgressionNiveles.equivalente(id);
    await _despuesDeEscribir((j) {
      if (!j.retosCompletados.contains(clave) ||
          (premio > 0 && !j.cobro(clave))) {
        return false;
      }
      if (puntaje == null) return true;
      if (clave == ProgressionNiveles.triviaClasica) {
        return j.ultimoPuntaje == puntaje;
      }
      return (j.recordsTrivia[clave] ?? -1) >= puntaje;
    });
    return ResultadoActividad(
      nueva: nueva,
      premio: premio,
      yaCobrada: premio == 0 && (_cache?.cobro(id) ?? false),
    );
  }

  @override
  Future<ResultadoCompra> comprarAccesorio(String id, {int? precio}) async {
    final articulo = catalogo.accesorios.where((a) => a.id == id).firstOrNull;
    if (articulo == null) return ResultadoCompra.invalido;
    final estado = await _peticion(
      () => datasource.comprar(id, precio ?? articulo.precio),
    );
    if (estado == 'precio_cambiado') {
      await cargar();
      return ResultadoCompra.precioCambiado;
    }
    await _despuesDeEscribir(
      (j) => switch (estado) {
        'comprado' =>
          j.accesorios.contains(id) &&
              j.preciosPagados[id] == (precio ?? articulo.precio),
        'ya_comprado' => j.accesorios.contains(id),
        _ => true,
      },
    );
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
    await _despuesDeEscribir(
      (j) =>
          !cambio ||
          (id == 'mochila' ? j.accesorioEspalda : j.accesorioEquipado) == id,
    );
    return cambio;
  }

  @override
  Future<bool> quitarAccesorio(String id) async {
    final cambio = await _peticion(() => datasource.quitar(id));
    await _despuesDeEscribir(
      (j) =>
          !cambio ||
          (j.accesorios.contains(id) &&
              j.accesorioEquipado != id &&
              j.accesorioEspalda != id),
    );
    return cambio;
  }
}
