import 'package:alojario/features/trivia/domain/reglas_trivia.dart';
import 'package:alojario/features/catalogo/domain/catalogo.dart';
import 'dart:convert';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:alojario/features/jugador/domain/entities/liga.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import '../../domain/entities/jugador.dart';
import '../../domain/entities/resultado_actividad.dart';
import '../../domain/repositories/jugador_repository.dart';
import '../../domain/usecases/comprar_accesorio.dart';
import '../../domain/usecases/otorgar_gotitas.dart';
import '../datasources/jugador_memory_datasource.dart';
import '../models/jugador_model.dart';

class JugadorRepositoryImpl implements JugadorRepository {
  const JugadorRepositoryImpl(this.datasource);
  final JugadorMemoryDataSource datasource;
  @override
  bool get enNube => false;
  @override
  Catalogo get catalogo => CatalogoJuego.demo;
  @override
  Future<Liga> consultarLiga() =>
      throw UnsupportedError('La liga requiere Supabase.');
  @override
  Future<void> cargar() => datasource.cargar();
  @override
  Jugador? obtener() => datasource.leer()?.toEntity();

  Jugador get _actual =>
      obtener() ?? (throw StateError('No existe un perfil activo.'));
  Future<void> _guardar(Jugador jugador) =>
      datasource.guardar(JugadorModel.fromEntity(jugador));

  @override
  Future<void> registrar({required String nombre, required String personaje}) =>
      _guardar(
        obtener()?.copyWith(nombre: nombre, personaje: personaje) ??
            Jugador(nombre: nombre, personaje: personaje),
      );

  @override
  Future<void> actualizarMascota(String personaje) =>
      _guardar(_actual.copyWith(personaje: personaje));

  @override
  Future<void> cambiarApodo(String anterior, String nombre) async {
    if (_actual.nombre != anterior) throw AppException.cambioPendiente;
    await _guardar(_actual.copyWith(nombre: nombre));
  }

  @override
  Future<Map<String, String>> partidasPendientes() async {
    final perfil = _actual;
    final marcas = {
      ...datasource.marcasPartidas(),
      for (final paso in perfil.pasosMapa.entries)
        paso.key: jsonEncode(paso.value),
    };
    marcas.removeWhere(
      (id, _) => perfil.retosCompletados.contains(
        id == 'trivia_clasica' ? ProgressionNiveles.triviaClasica : id,
      ),
    );
    return marcas;
  }

  @override
  Future<void> descartarPartida(String id, String marca) async {
    if ((await partidasPendientes())[id] != marca) {
      throw AppException.cambioPendiente;
    }
    final perfil = _actual;
    if (perfil.pasosMapa.containsKey(id)) {
      await _guardar(
        perfil.copyWith(pasosMapa: {...perfil.pasosMapa}..remove(id)),
      );
    } else {
      await datasource.descartarPartida(id);
    }
  }

  @override
  Future<void> guardarPasoMapa(String actividad, int paso) async {
    final perfil = _actual;
    final pasos = {...?perfil.pasosMapa[actividad], paso}.toList()..sort();
    await _guardar(perfil.conPasos(actividad, pasos));
  }

  @override
  Future<Map<String, dynamic>?> leerProgresoJuego(String juego) async =>
      datasource.leerPartida(juego);
  @override
  Future<void> guardarProgresoJuego(String juego, Map<String, dynamic> datos) =>
      datasource.guardarPartida(juego, datos);

  @override
  Future<ResultadoActividad> completarActividad(
    String id, {
    int? puntaje,
    int premioLocal = 0,
  }) async {
    var perfil = _actual;
    final cobrada = perfil.cobro(id);
    final nueva = !perfil.retosCompletados.contains(id);
    final importe = nueva && !cobrada ? premioLocal : 0;
    final trivia = id == ProgressionNiveles.triviaClasica;
    if (trivia) {
      if (puntaje == null || !ReglasTrivia.validaClasica(puntaje)) {
        throw ArgumentError('Puntaje inválido');
      }
      perfil = perfil.copyWith(
        ultimoPuntaje: puntaje,
        mejorPuntaje: puntaje > perfil.mejorPuntaje
            ? puntaje
            : perfil.mejorPuntaje,
      );
    }
    final mejora =
        id.startsWith('trivia_nivel_') &&
        puntaje != null &&
        puntaje > (perfil.recordsTrivia[id] ?? -1);
    if (mejora) {
      perfil = perfil.copyWith(
        recordsTrivia: {...perfil.recordsTrivia, id: puntaje},
      );
    }
    if (nueva) {
      perfil = perfil.copyWith(
        pasosMapa: {...perfil.pasosMapa}..remove(id),
        retosCompletados: [...perfil.retosCompletados, id],
      );
      if (importe > 0) perfil = OtorgarGotitas.acreditar(perfil, id, importe);
    }
    if (nueva || trivia || mejora) await _guardar(perfil);
    return ResultadoActividad(
      nueva: nueva,
      premio: importe,
      yaCobrada: cobrada,
    );
  }

  @override
  Future<ResultadoCompra> comprarAccesorio(String id, {int? precio}) async {
    if (precio != null &&
        catalogo.accesorios.where((a) => a.id == id).firstOrNull?.precio !=
            precio) {
      return ResultadoCompra.precioCambiado;
    }
    final (resultado, perfil) = ComprarAccesorio.evaluar(obtener(), id);
    if (perfil != null) await _guardar(perfil);
    return resultado;
  }

  @override
  Future<bool> equiparAccesorio(String id) async {
    final perfil = _actual;
    if (!perfil.accesorios.contains(id)) return false;
    await _guardar(ComprarAccesorio.equipar(perfil, id));
    return true;
  }

  @override
  Future<bool> quitarAccesorio(String id) async {
    final perfil = _actual;
    final cabeza = perfil.accesorioEquipado == id;
    final espalda = perfil.accesorioEspalda == id;
    if (!cabeza && !espalda) return false;
    await _guardar(
      perfil.copyWith(quitarAccesorio: cabeza, quitarAccesorioEspalda: espalda),
    );
    return true;
  }
}
