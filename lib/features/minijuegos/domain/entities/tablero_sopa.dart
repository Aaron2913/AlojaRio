import 'dart:collection';

import '../usecases/validar_trayecto_letras.dart';
import 'palabra_oculta.dart';

class TableroSopa {
  TableroSopa(this.nivel);

  final NivelSopaLetras nivel;
  final _seleccion = <int>[];
  final _encontradas = <String, List<int>>{};
  late final seleccion = UnmodifiableListView(_seleccion);
  late final encontradas = UnmodifiableMapView(_encontradas);

  bool get terminado => _encontradas.length == nivel.objetivos.length;
  String get texto => _seleccion
      .map((i) => nivel.filas[i ~/ nivel.tamano][i % nivel.tamano])
      .join();

  bool tocar(int posicion) {
    if (terminado || posicion < 0 || posicion >= nivel.tamano * nivel.tamano) {
      return false;
    }
    if (_seleccion.length > 1 &&
        posicion == _seleccion[_seleccion.length - 2]) {
      deshacer();
      return true;
    }
    if (!const ValidarTrayectoLetras()(
      _seleccion,
      posicion,
      columnas: nivel.tamano,
    )) {
      return false;
    }
    _seleccion.add(posicion);
    return true;
  }

  void deshacer() {
    if (_seleccion.isNotEmpty) _seleccion.removeLast();
  }

  void cancelar() => _seleccion.clear();

  String? verificar() {
    final acierto = const ValidarPalabraSopa()(
      _seleccion,
      nivel.objetivos,
      _encontradas.keys.toSet(),
      filas: nivel.filas,
      columnas: nivel.tamano,
    );
    if (acierto == null) return null;
    _encontradas[acierto.texto] = List.unmodifiable(_seleccion);
    cancelar();
    return acierto.texto;
  }

  Map<String, dynamic> guardar() => {
    'nivel': nivel.numero,
    'encontradas': _encontradas.keys.toList(),
    'completado': terminado,
  };

  void restaurar(Map<String, dynamic> progreso) {
    final palabras = progreso['encontradas'];
    if (palabras is! List ||
        (progreso.containsKey('nivel') && progreso['nivel'] != nivel.numero)) {
      throw const FormatException('Partida de sopa incompatible');
    }
    final validas = {
      for (final objetivo in nivel.objetivos)
        if (palabras.contains(objetivo.texto))
          objetivo.texto: List<int>.unmodifiable(objetivo.posiciones),
    };
    if (validas.length != palabras.length) {
      throw const FormatException('Palabras de otra edición o repetidas');
    }
    cancelar();
    _encontradas
      ..clear()
      ..addAll(validas);
  }
}
