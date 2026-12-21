import 'package:flutter/foundation.dart';
import '../../domain/entities/pregunta.dart';

class TriviaController extends ChangeNotifier {
  TriviaController(this.preguntas);
  final List<Pregunta> preguntas;
  final _respuestas = <int>[];
  int _preguntaActual = 0;
  int _puntaje = 0;
  int? _respuestaElegida;
  int get preguntaActual => _preguntaActual;
  int get puntaje => _puntaje;
  int? get respuestaElegida => _respuestaElegida;
  Map<String, dynamic> get progreso => {
    'respuestas': List<int>.of(_respuestas),
  };
  bool get respondido => respuestaElegida != null;
  bool get terminado => preguntaActual >= preguntas.length;
  Pregunta? get actual => terminado ? null : preguntas[preguntaActual];

  void responder(int indice) {
    if (terminado ||
        respondido ||
        indice < 0 ||
        indice >= actual!.opciones.length) {
      return;
    }
    _respuestaElegida = indice;
    if (actual!.esCorrecta(indice)) _puntaje++;
    notifyListeners();
  }

  /// En niveles la última respuesta permanece visible hasta confirmar el premio.
  bool siguiente({bool mantenerUltima = false}) {
    if (!respondido || terminado || _respuestas.length > preguntaActual) {
      return false;
    }
    _respuestas.add(respuestaElegida!);
    if (!mantenerUltima || preguntaActual < preguntas.length - 1) {
      _preguntaActual++;
      _respuestaElegida = null;
    }
    notifyListeners();
    return true;
  }

  void restaurar(Map<String, dynamic> estado, {bool mantenerUltima = false}) {
    final lista = estado['respuestas'];
    if (lista is! List || lista.length > preguntas.length) {
      throw const FormatException('Partida de trivia incompatible');
    }
    var aciertos = 0;
    for (final (n, opcion) in lista.indexed) {
      if (opcion is! int ||
          opcion < 0 ||
          opcion >= preguntas[n].opciones.length) {
        throw const FormatException('Respuesta inválida');
      }
      if (preguntas[n].esCorrecta(opcion)) aciertos++;
    }
    _respuestas
      ..clear()
      ..addAll(lista.cast<int>());
    _puntaje = aciertos;
    final ultima =
        mantenerUltima && lista.isNotEmpty && lista.length == preguntas.length;
    _preguntaActual = ultima ? lista.length - 1 : lista.length;
    _respuestaElegida = ultima ? _respuestas.last : null;
    notifyListeners();
  }

  void reiniciar() {
    _respuestas.clear();
    _preguntaActual = 0;
    _puntaje = 0;
    _respuestaElegida = null;
    notifyListeners();
  }
}
