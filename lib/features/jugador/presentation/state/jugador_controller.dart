import 'package:flutter/foundation.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/jugador/domain/entities/resultado_actividad.dart';
import '../../domain/entities/jugador.dart';
import '../../domain/entities/accesorio.dart';
import '../../domain/repositories/jugador_repository.dart';
import '../../domain/repositories/jugador_cloud_actions.dart';
import '../../domain/usecases/comprar_accesorio.dart';
import '../../domain/usecases/guardar_jugador.dart';
import '../../domain/usecases/registrar_resultado.dart';
import '../../domain/usecases/otorgar_gotitas.dart';

/// Controla el estado compartido. En modo nube ESPERA a PostgreSQL antes de
/// actualizar la pantalla: el dispositivo no inventa saldos ni compras.
class JugadorController extends ChangeNotifier {
  JugadorController(this._repository);
  final JugadorRepository _repository;
  JugadorCloudActions? get _cloud => _repository is JugadorCloudActions
      ? _repository as JugadorCloudActions
      : null;
  bool get conectadoANube => _cloud != null;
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

  // Se usa para retomar un tablero sin guardar los datos del niño en el dispositivo.
  final Map<String, Map<String, dynamic>> _partidasDemo = {};

  Future<Map<String, dynamic>?> cargarProgresoJuego(String juego) async =>
      _cloud != null ? _cloud!.leerProgresoJuego(juego) : _partidasDemo[juego];

  Future<void> guardarProgresoJuego(
    String juego,
    Map<String, dynamic> datos,
  ) async {
    if (_cloud != null) {
      await _cloud!.guardarProgresoJuego(juego, datos);
    } else {
      _partidasDemo[juego] = datos;
    }
  }

  void recargar() => notifyListeners();

  Future<T> _ejecutar<T>(Future<T> Function() accion) async {
    _operaciones++;
    notifyListeners();
    try {
      return await accion();
    } finally {
      _operaciones--;
      notifyListeners();
    }
  }

  Future<void> seleccionar({
    required String nombre,
    required String personaje,
  }) async {
    await _ejecutar(() async {
      if (_cloud != null) {
        await _cloud!.registrar(nombre: nombre, personaje: personaje);
      } else {
        GuardarJugador(_repository)(nombre: nombre, personaje: personaje);
      }
    });
  }

  Future<void> cambiarMascota(String personaje) async {
    if (!const {'Goti', 'Tuga', 'Coli'}.contains(personaje)) {
      throw ArgumentError.value(personaje, 'personaje', 'Compañero no válido');
    }
    await _ejecutar(() async {
      if (_cloud != null) {
        await _cloud!.actualizarMascota(personaje);
        return;
      }
      final actual = jugador;
      if (actual == null) throw StateError('No existe un perfil activo.');
      _repository.guardar(actual.copyWith(personaje: personaje));
    });
  }

  Future<bool> otorgar({
    required String actividad,
    required int cantidad,
  }) async => _ejecutar(() async {
    if (_cloud != null) {
      return (await _cloud!.completarActividad(actividad)).premio > 0;
    }
    return OtorgarGotitas(_repository)(
      actividad: actividad,
      cantidad: cantidad,
    );
  });

  Future<ResultadoActividad> completarNivel(
    JuegoNivel juego,
    int nivel, {
    int? puntaje,
  }) async {
    if (!desbloqueado(juego, nivel)) {
      throw StateError('Completa primero el nivel anterior.');
    }
    if (juego == JuegoNivel.trivia
        ? puntaje == null || puntaje < 2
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
  }) => _ejecutar(() async {
    if (_cloud != null) return _cloud!.completarActividad(id, puntaje: puntaje);
    final actual = jugador;
    if (actual == null) throw StateError('No existe un perfil activo.');
    final nueva = !actual.retosCompletados.contains(id);
    final cobrada = actual.cobro(id);
    final importe = nueva && !cobrada && premio > 0 ? premio : 0;
    if (nueva) {
      final actualizado = actual.copyWith(
        retosCompletados: [...actual.retosCompletados, id],
      );
      _repository.guardar(
        importe == 0
            ? actualizado
            : OtorgarGotitas.acreditar(actualizado, id, importe),
      );
    }
    return ResultadoActividad(
      nueva: nueva,
      premio: importe,
      yaCobrada: cobrada,
    );
  });

  Future<ResultadoActividad> finalizarTrivia(int puntos) => _ejecutar(() async {
    const id = ProgressionNiveles.triviaClasica;
    if (_cloud != null) return _cloud!.completarActividad(id, puntaje: puntos);
    if (jugador == null) throw StateError('No existe un perfil activo.');
    RegistrarResultado(_repository).trivia(puntos);
    const importe = ProgressionNiveles.premioTriviaClasica;
    final nueva = OtorgarGotitas(_repository)(actividad: id, cantidad: importe);
    return ResultadoActividad(
      nueva: nueva,
      premio: nueva ? importe : 0,
      yaCobrada: !nueva,
    );
  });

  Future<bool> registrarTrivia(int puntos) async =>
      (await finalizarTrivia(puntos)).premio > 0;

  Future<bool> completarMision() async =>
      (await completarNivel(JuegoNivel.limpieza, 1)).premio > 0;

  Future<ResultadoCompra> comprar(String id) async => _ejecutar(() async {
    if (_cloud != null) return _cloud!.comprarAccesorio(id);
    return ComprarAccesorio(_repository)(id);
  });

  Future<bool> equipar(String id) async => _ejecutar(() async {
    if (_cloud != null) return _cloud!.equiparAccesorio(id);
    final actual = jugador;
    if (actual == null || !actual.accesorios.contains(id)) return false;
    _repository.guardar(
      actual.copyWith(
        accesorioEquipado: id == 'mochila' ? actual.accesorioEquipado : id,
        accesorioEspalda: id == 'mochila' ? 'mochila' : actual.accesorioEspalda,
      ),
    );
    return true;
  });

  String? get nombreAccesorio {
    final id = accesorioEquipado;
    return id == null ? null : CatalogoAccesorios.porId(id)?.nombre;
  }
}
