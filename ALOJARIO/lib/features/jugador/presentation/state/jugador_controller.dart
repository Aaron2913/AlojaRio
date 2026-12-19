import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/jugador/domain/entities/resultado_actividad.dart';
import '../../domain/entities/jugador.dart';
import '../../domain/entities/accesorio.dart';
import '../../domain/repositories/jugador_repository.dart';
import '../../domain/usecases/comprar_accesorio.dart';
import '../../domain/usecases/guardar_jugador.dart';
import '../../domain/usecases/registrar_resultado.dart';
import 'package:alojario/core/error/app_exception.dart';

/// Controla el estado compartido. En modo nube ESPERA a PostgreSQL antes de
/// actualizar la pantalla: el dispositivo no inventa saldos ni compras.
class JugadorController extends ChangeNotifier {
  JugadorController(this._repository);
  final JugadorRepository _repository;
  bool get conectadoANube => _repository.enNube;
  Future<void>? _cola;
  bool _cerrado = false;
  AppException? _pendiente;
  AppException? get errorSincronizacion => _pendiente;
  int _operaciones = 0;
  bool get ocupado => _operaciones > 0;
  Jugador? get jugador => _repository.obtener();
  int get gotitas => jugador?.gotitas ?? 0;
  int get puntosLiga => jugador?.puntosLiga ?? 0;
  int get estrellas => jugador?.estrellas ?? 0;
  List<String> get accesorios => jugador?.accesorios ?? const [];
  String? get accesorioEquipado => jugador?.accesorioEquipado;
  String? get accesorioEspalda => jugador?.accesorioEspalda;
  bool completo(String id) => jugador?.retosCompletados.contains(id) ?? false;
  int nivelActual(JuegoNivel juego) =>
      juego.siguiente(jugador?.retosCompletados ?? const []);
  bool desbloqueado(JuegoNivel juego, int nivel) =>
      completo(juego.actividad(nivel)) || nivel <= nivelActual(juego);
  int premioDisponible(JuegoNivel juego, int nivel) {
    final id = juego.actividad(nivel);
    return completo(id) || (jugador?.cobro(id) ?? false)
        ? 0
        : juego.premio(nivel);
  }

  Future<Map<String, dynamic>?> cargarProgresoJuego(String juego) => _ejecutar(
    () => _repository.leerProgresoJuego(juego),
    afectaPerfil: false,
  );

  Future<void> guardarProgresoJuego(
    String juego,
    Map<String, dynamic> datos,
  ) async {
    final copia = jsonDecode(jsonEncode(datos)) as Map<String, dynamic>;
    return _ejecutar(
      () => _repository.guardarProgresoJuego(juego, copia),
      afectaPerfil: false,
    );
  }

  Future<void> recargar() => _ejecutar(_repository.cargar);

  // Cada operación espera a la anterior, incluso si aquella falló. El error
  // llega a quien lanzó la operación sin bloquear los siguientes reintentos.
  Future<T> _ejecutar<T>(
    Future<T> Function() accion, {
    bool afectaPerfil = true,
  }) async {
    if (_cerrado) throw StateError('Controlador cerrado');
    final anterior = _cola;
    final fin = Completer<void>();
    _cola = fin.future;
    _operaciones++;
    if (afectaPerfil) notifyListeners();
    try {
      if (anterior != null) await anterior;
      final resultado = await accion();
      if (afectaPerfil) _pendiente = null;
      return resultado;
    } on AppException catch (error) {
      if (afectaPerfil && conectadoANube) _pendiente = error;
      rethrow;
    } finally {
      _operaciones--;
      if (_cola == fin.future) _cola = null;
      fin.complete();
      if (!_cerrado) notifyListeners();
    }
  }

  @override
  void dispose() {
    _cerrado = true;
    super.dispose();
  }

  Future<void> seleccionar({
    required String nombre,
    required String personaje,
  }) => _ejecutar(
    () => GuardarJugador(_repository)(nombre: nombre, personaje: personaje),
  );

  Future<void> cambiarMascota(String personaje) async {
    GuardarJugador.validarMascota(personaje);
    await _ejecutar(() => _repository.actualizarMascota(personaje));
  }

  Future<bool> otorgar({
    required String actividad,
    required int cantidad,
  }) async {
    if (actividad.trim().isEmpty || cantidad <= 0) {
      throw ArgumentError('Recompensa inválida');
    }
    return (await _registrarReto(actividad, cantidad)).premio > 0;
  }

  Future<ResultadoActividad> completarNivel(
    JuegoNivel juego,
    int nivel, {
    int? puntaje,
  }) async {
    if (!desbloqueado(juego, nivel)) {
      throw StateError('Completa primero el nivel anterior.');
    }
    if (juego == JuegoNivel.trivia
        ? puntaje == null ||
              puntaje < 2 ||
              puntaje > const [5, 6, 7, 8, 10][nivel - 1]
        : puntaje != null) {
      throw ArgumentError('Puntaje inválido para esta actividad.');
    }
    return _registrarReto(
      juego.actividad(nivel),
      juego.premio(nivel),
      puntaje: puntaje,
    );
  }

  bool get sectorCompleto =>
      RetoSector.requisitos.every((reto) => completo(reto.id));

  Future<ResultadoActividad> completarSector(RetoSector reto) async {
    if (reto == RetoSector.mision && !sectorCompleto) {
      throw StateError('Completa los cuatro retos de La Tebaida.');
    }
    return _registrarReto(reto.id, reto.premio);
  }

  // Compatibilidad con los retos del mapa y clientes anteriores.
  Future<bool> completarReto(String id, {int premio = 0}) async {
    if (id == ProgressionNiveles.misionAnterior) return completarMision();
    for (final reto in RetoSector.values) {
      if (id == reto.id) return (await completarSector(reto)).nueva;
    }
    for (final juego in JuegoNivel.values) {
      final prefijo = '${juego.prefijo}_nivel_';
      if (!id.startsWith(prefijo)) continue;
      final nivel = int.tryParse(id.substring(prefijo.length));
      if (nivel == null || juego.actividad(nivel) != id) {
        throw ArgumentError.value(id, 'id');
      }
      return (await completarNivel(juego, nivel)).nueva;
    }
    return (await _registrarReto(id, premio)).nueva;
  }

  Future<ResultadoActividad> _registrarReto(
    String id,
    int premio, {
    int? puntaje,
  }) => _ejecutar(
    () => _repository.completarActividad(
      id,
      puntaje: puntaje,
      premioLocal: premio,
    ),
  );

  Future<ResultadoActividad> finalizarTrivia(int puntos) =>
      _ejecutar(() => RegistrarResultado(_repository).trivia(puntos));

  Future<bool> registrarTrivia(int puntos) async =>
      (await finalizarTrivia(puntos)).premio > 0;

  Future<bool> completarMision() async =>
      (await completarNivel(JuegoNivel.limpieza, 1)).premio > 0;

  Future<ResultadoCompra> comprar(String id) =>
      _ejecutar(() => _repository.comprarAccesorio(id));

  Future<bool> equipar(String id) =>
      _ejecutar(() => _repository.equiparAccesorio(id));

  String? get nombreAccesorio {
    final id = accesorioEquipado;
    return id == null ? null : CatalogoAccesorios.porId(id)?.nombre;
  }
}
