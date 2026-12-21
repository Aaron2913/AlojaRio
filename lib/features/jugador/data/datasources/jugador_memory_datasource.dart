import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/core/error/app_exception.dart';
import '../models/jugador_model.dart';

/// Perfil y tableros comparten una única escritura. La clave v3 permite
/// recuperar perfiles anteriores que todavía no incorporaban partidas.
class JugadorMemoryDataSource {
  JugadorMemoryDataSource({Future<SharedPreferences> Function()? abrir})
    : _abrir = abrir ?? SharedPreferences.getInstance;
  final Future<SharedPreferences> Function() _abrir;
  static const clave = 'alojario_jugador_v3';
  JugadorModel? _actual;
  SharedPreferences? _storage;

  Future<void> cargar() async {
    try {
      final storage = await _abrir();
      await storage.reload();
      final json = storage.getString(clave);
      JugadorModel? modelo;
      if (json != null) {
        final datos = jsonDecode(json) as Map<String, dynamic>;
        modelo = JugadorModel(datos: datos);
        final jugador = modelo.toEntity();
        if (jugador.nombre.trim().isEmpty ||
            jugador.gotitas < 0 ||
            (datos.containsKey('partidas') && datos['partidas'] is! Map)) {
          throw AppException.lectura;
        }
      }
      _storage = storage;
      _actual = modelo;
    } catch (_) {
      throw AppException.lectura;
    }
  }

  JugadorModel? leer() => _actual;

  Map<String, dynamic> get _partidas =>
      _actual?.datos['partidas'] as Map<String, dynamic>? ?? const {};

  Map<String, String> marcasPartidas() => {
    for (final e in _partidas.entries)
      if (e.value is Map && e.value['completado'] != true)
        e.key: jsonEncode(e.value),
  };

  Future<void> descartarPartida(String id) => guardar(
    JugadorModel(
      datos: {
        'partidas': {..._partidas}..remove(id),
      },
    ),
  );

  Map<String, dynamic>? leerPartida(String juego) {
    final partida = _partidas[juego];
    if (partida == null) return null;
    if (partida is! Map) throw AppException.lectura;
    return jsonDecode(jsonEncode(partida)) as Map<String, dynamic>;
  }

  Future<void> guardarPartida(String juego, Map<String, dynamic> datos) async {
    if (_actual == null) throw StateError('No existe un perfil activo.');
    await guardar(
      JugadorModel(
        datos: {
          'partidas': {..._partidas, juego: datos},
        },
      ),
    );
  }

  Future<void> guardar(JugadorModel modelo) async {
    final texto = jsonEncode({...?_actual?.datos, ...modelo.datos});
    final storage = _storage;
    if (storage != null) {
      try {
        final guardado = await storage.setString(clave, texto);
        if (!guardado) throw AppException.escritura;
      } catch (_) {
        // SharedPreferences puede cambiar su caché antes de confirmar en disco.
        try {
          await storage.reload();
        } catch (_) {
          /* Se conserva el último perfil confirmado. */
        }
        throw AppException.escritura;
      }
    }
    _actual = JugadorModel(datos: jsonDecode(texto) as Map<String, dynamic>);
  }
}
