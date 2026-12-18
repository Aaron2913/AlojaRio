import '../entities/medalla.dart';

class EvaluarMedallas {
  List<Medalla> call({
    required int mejorPuntaje,
    required bool misionCompletada,
  }) => [
    Medalla('Guardián del Agua', mejorPuntaje >= 0),
    Medalla('Experto en Trivia', mejorPuntaje >= 3),
    Medalla('Héroe del Río', mejorPuntaje == 5),
    Medalla('Protector del Río', misionCompletada),
  ];
}
