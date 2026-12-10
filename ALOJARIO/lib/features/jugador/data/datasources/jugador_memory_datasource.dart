import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/jugador_model.dart';

/// Caché síncrona + persistencia local en preferencias del dispositivo.
/// La implementación es local: no transmite datos de menores a servidores.
class JugadorMemoryDataSource {
  static const clave = 'alojario_jugador_v3';
  JugadorModel? _actual;
  SharedPreferences? _storage;

  Future<void> cargar() async {
    _storage = await SharedPreferences.getInstance();
    final json = _storage!.getString(clave);
    if (json == null) return;
    try {
      final value = jsonDecode(json);
      if (value is Map<String, dynamic>) {
        _actual = JugadorModel(datos: value);
      }
    } catch (_) {
      // Ignorar registros antiguos corruptos sin bloquear el arranque.
    }
  }

  JugadorModel? leer() => _actual;
  void guardar(JugadorModel modelo) {
    _actual = modelo;
    final texto = jsonEncode(modelo.datos);
    // Se mantiene sincronizada la caché para que la interfaz reaccione
    // inmediatamente; SharedPreferences serializa la escritura en disco.
    _storage?.setString(clave, texto);
  }
}
