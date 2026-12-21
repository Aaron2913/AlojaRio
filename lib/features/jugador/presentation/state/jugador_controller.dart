import 'package:alojario/features/trivia/domain/reglas_trivia.dart';
import 'package:alojario/features/catalogo/domain/catalogo.dart';
import 'package:alojario/features/jugador/domain/entities/liga.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/jugador/domain/entities/resultado_actividad.dart';
import '../../domain/entities/jugador.dart';
import '../../domain/repositories/jugador_repository.dart';
import '../../domain/usecases/comprar_accesorio.dart';
import '../../domain/usecases/guardar_jugador.dart';
import '../../domain/usecases/registrar_resultado.dart';
import 'package:alojario/core/error/app_exception.dart';

typedef PartidaPendiente = ({String id, String titulo, String marca});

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
  Jugador? get jugador => _cerrado ? null : _repository.obtener();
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
      juego.disponible(nivel, jugador?.retosCompletados ?? const []);
  int premioDisponible(JuegoNivel juego, int nivel) {
    final id = juego.actividad(nivel);
    return completo(id) || (jugador?.cobro(id) ?? false)
        ? 0
        : catalogo.premio(id);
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

  List<int> pasosMapa(String id) => jugador?.pasosMapa[id] ?? const [];

  Future<void> guardarPasoMapa(String id, int paso) => _ejecutar(() async {
    if (jugador == null) throw AppException.sesion;
    if (completo(id) || pasosMapa(id).contains(paso)) return;
    catalogo.validarPasos(id, [...pasosMapa(id), paso]..sort());
    await _repository.guardarPasoMapa(id, paso);
  }, afectaPerfil: false);

  // Solo se comparte la lectura que ocupa el último puesto en la cola.
  // Una petición posterior a una escritura debe ver el resultado de esa escritura.
  Future<void>? _recarga;
  bool get actualizando => _recarga != null;

  Future<void> recargar() {
    if (_cerrado) return Future.error(AppException.sesion);
    final pendiente = _recarga;
    if (pendiente != null) return pendiente;
    final carga = Completer<void>();
    _recarga = carga.future;
    carga.complete(_ejecutar(_repository.cargar, recarga: carga.future));
    return carga.future;
  }

  // Cada operación espera a la anterior, incluso si aquella falló. El error
  // llega a quien lanzó la operación sin bloquear los siguientes reintentos.
  Future<T> _ejecutar<T>(
    Future<T> Function() accion, {
    bool afectaPerfil = true,
    Future<void>? recarga,
  }) async {
    if (_cerrado) throw StateError('Controlador cerrado');
    if (recarga == null) _recarga = null;
    final anterior = _cola;
    final fin = Completer<void>();
    _cola = fin.future;
    _operaciones++;
    if (afectaPerfil) notifyListeners();
    try {
      if (anterior != null) await anterior;
      if (_cerrado) throw AppException.sesion;
      final resultado = await accion();
      if (_cerrado) throw AppException.sesion;
      if (afectaPerfil) _pendiente = null;
      return resultado;
    } on AppException catch (error) {
      if (afectaPerfil && conectadoANube) _pendiente = error;
      rethrow;
    } finally {
      if (recarga != null && identical(_recarga, recarga)) _recarga = null;
      _operaciones--;
      if (_cola == fin.future) _cola = null;
      fin.complete();
      if (!_cerrado) notifyListeners();
    }
  }

  @override
  void dispose() {
    _cerrado = true;
    _recarga = null;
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

  Future<void> cambiarApodo(String nombre) {
    final anterior = jugador?.nombre;
    return _ejecutar(() async {
      if (anterior == null) throw AppException.sesion;
      if (!GuardarJugador.apodoValido(nombre)) {
        throw ArgumentError('Apodo inválido');
      }
      if (nombre.trim() != anterior) {
        await _repository.cambiarApodo(anterior, nombre.trim());
      }
    });
  }

  Map<String, String> get _titulosPartidas => {
    for (final juego in JuegoNivel.values)
      for (int n = 1; n <= ProgressionNiveles.maximo; n++)
        juego.actividad(n): '${juego.titulo} · Nivel $n',
    'trivia_clasica': 'Trivia clásica',
    'viaje_pasado': 'Viaje al pasado',
    'reto_descubre': '¡Toca y descubre!',
    'reto_recoge': '¡Rescata el río!',
    'reto_album': 'Álbum natural',
    for (final barrio in catalogo.barrios)
      'historia_${barrio.id}': 'Historia de ${barrio.nombre}',
  };

  Future<List<PartidaPendiente>> partidasPendientes() => _ejecutar(() async {
    if (jugador == null) throw AppException.sesion;
    final marcas = await _repository.partidasPendientes();
    return [
      for (final entrada in _titulosPartidas.entries)
        if (marcas.containsKey(entrada.key))
          (id: entrada.key, titulo: entrada.value, marca: marcas[entrada.key]!),
    ];
  }, afectaPerfil: false);

  Future<void> descartarPartida(PartidaPendiente partida) =>
      _ejecutar(() async {
        if (jugador == null) throw AppException.sesion;
        if (!_titulosPartidas.containsKey(partida.id)) {
          throw AppException.cambioPendiente;
        }
        await _repository.descartarPartida(partida.id, partida.marca);
      });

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
        ? !ReglasTrivia.aprobada(nivel, puntaje)
        : puntaje != null) {
      throw ArgumentError('Puntaje inválido para esta actividad.');
    }
    return _registrarReto(
      juego.actividad(nivel),
      conectadoANube ? 0 : juego.premio(nivel),
      puntaje: puntaje,
    );
  }

  bool get sectorCompleto =>
      RetoSector.requisitos.every((reto) => completo(reto.id));

  Future<ResultadoActividad> completarSector(RetoSector reto) async {
    if (reto == RetoSector.mision && !sectorCompleto) {
      throw StateError('Completa los cuatro retos de La Tebaida.');
    }
    return _registrarReto(reto.id, conectadoANube ? 0 : reto.premio);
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

  Future<ResultadoCompra> comprar(String id, {int? precio}) =>
      _ejecutar(() => _repository.comprarAccesorio(id, precio: precio));

  Future<bool> equipar(String id) =>
      _ejecutar(() => _repository.equiparAccesorio(id));

  Future<bool> quitar(String id) =>
      _ejecutar(() => _repository.quitarAccesorio(id));

  Catalogo get catalogo => _repository.catalogo;
  Future<Liga> consultarLiga() =>
      _ejecutar(_repository.consultarLiga, afectaPerfil: false);

  String? get nombreAccesorio {
    final id = accesorioEquipado;
    return id == null
        ? null
        : catalogo.accesorios.where((a) => a.id == id).firstOrNull?.nombre;
  }
}
