import 'package:flutter/foundation.dart';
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
  bool _ocupado = false;
  bool get ocupado => _ocupado;
  Jugador? get jugador => _repository.obtener();
  int get gotitas => jugador?.gotitas ?? 0;
  int get puntosLiga => jugador?.puntosLiga ?? 0;
  int get estrellas => jugador?.estrellas ?? 0;
  List<String> get accesorios => jugador?.accesorios ?? const [];
  String? get accesorioEquipado => jugador?.accesorioEquipado;
  String? get accesorioEspalda => jugador?.accesorioEspalda;
  bool completo(String id) => jugador?.retosCompletados.contains(id) ?? false;
  int nivelActual(String juego) {
    for (int nivel = 1; nivel <= 5; nivel++) {
      if (!completo('${juego}_nivel_$nivel')) return nivel;
    }
    return 5;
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
    _ocupado = true;
    notifyListeners();
    try {
      return await accion();
    } finally {
      _ocupado = false;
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
    if (_cloud != null) return _cloud!.completarActividad(actividad);
    return OtorgarGotitas(_repository)(
      actividad: actividad,
      cantidad: cantidad,
    );
  });

  Future<bool> completarReto(String id, {int premio = 0}) async => _ejecutar(
    () async {
      if (_cloud != null) {
        final antes = completo(id);
        await _cloud!.completarActividad(id);
        return !antes && completo(id);
      }
      final actual = jugador;
      if (actual == null || actual.retosCompletados.contains(id)) return false;
      _repository.guardar(
        actual.copyWith(retosCompletados: [...actual.retosCompletados, id]),
      );
      if (premio > 0) {
        OtorgarGotitas(_repository)(actividad: id, cantidad: premio);
      }
      return true;
    },
  );

  Future<bool> registrarTrivia(int puntos) async => _ejecutar(() async {
    if (_cloud != null) {
      return _cloud!.completarActividad('trivia_agua', puntaje: puntos);
    }
    RegistrarResultado(_repository).trivia(puntos);
    return OtorgarGotitas(_repository)(
      actividad: 'trivia_agua',
      cantidad: PremiosGotitas.triviaAgua,
    );
  });

  Future<bool> completarMision() async => _ejecutar(() async {
    if (_cloud != null) return _cloud!.completarActividad('limpiar_rio');
    RegistrarResultado(_repository).mision();
    return OtorgarGotitas(_repository)(
      actividad: 'limpiar_rio',
      cantidad: PremiosGotitas.limpiarRio,
    );
  });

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
