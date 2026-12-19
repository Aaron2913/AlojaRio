import 'package:flutter/foundation.dart';
import '../../domain/entities/pregunta.dart';

class TriviaController extends ChangeNotifier {
  TriviaController(this.preguntas);
  final List<Pregunta> preguntas;
  int preguntaActual = 0;
  int puntaje = 0;
  int? respuestaElegida;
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
    respuestaElegida = indice;
    if (actual!.esCorrecta(indice)) puntaje++;
    notifyListeners();
  }

  void siguiente() {
    if (!respondido || terminado) return;
    preguntaActual++;
    respuestaElegida = null;
    notifyListeners();
  }

  void reiniciar() {
    preguntaActual = 0;
    puntaje = 0;
    respuestaElegida = null;
    notifyListeners();
  }
}
