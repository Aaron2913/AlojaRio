import 'dart:collection';

import 'mision_sauces.dart';

/// La exploración previa y las preguntas de cada estación se guardan juntas.
class AvanceSauces {
  AvanceSauces(this.mision, this.meta) : _explorando = meta > 0;

  final MisionSauces mision;
  final int meta;
  final _hallazgos = <int>{};
  late final hallazgos = UnmodifiableSetView(_hallazgos);
  bool _explorando;
  int _indice = 0;

  bool get exploracionLista => hallazgos.length == meta;
  bool get explorando => _explorando;
  int get indice => _indice;

  bool descubrir(int elemento) {
    if (!_explorando) throw StateError('Exploración finalizada');
    RangeError.checkValueInInterval(elemento, 0, meta - 1);
    if (mision.nivel == 5 && _hallazgos.remove(elemento)) return false;
    _hallazgos.add(elemento);
    return true;
  }

  void iniciarPreguntas() {
    if (exploracionLista) _explorando = false;
  }

  bool avanzar(int? respuesta) {
    if (_explorando ||
        respuesta != mision.preguntas[_indice].correcta ||
        _indice + 1 >= mision.preguntas.length) {
      return false;
    }
    _indice++;
    return true;
  }

  Map<String, dynamic> get progreso => {
    'indice': indice,
    'explorando': explorando,
    'hallazgos': hallazgos.toList(),
  };

  void restaurar(Map<String, dynamic> datos) {
    final lista = datos['hallazgos'];
    final paso = datos['indice'];
    final enExploracion = datos['explorando'];
    if (lista is! List ||
        lista.any((i) => i is! int || i < 0 || i >= meta) ||
        lista.toSet().length != lista.length ||
        paso is! int ||
        paso < 0 ||
        paso >= mision.preguntas.length ||
        enExploracion is! bool ||
        (!enExploracion && lista.length != meta)) {
      throw const FormatException('Estación incompatible');
    }
    _hallazgos
      ..clear()
      ..addAll(lista.cast<int>());
    _explorando = enExploracion && meta > 0;
    _indice = _explorando ? 0 : paso;
  }
}
