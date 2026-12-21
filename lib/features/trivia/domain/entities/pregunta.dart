class Pregunta {
  const Pregunta({
    required this.texto,
    required this.opciones,
    required this.indiceCorrecto,
  });
  final String texto;
  final List<String> opciones;
  final int indiceCorrecto;
  int get correcta => indiceCorrecto;
  bool esCorrecta(int opcion) => indiceCorrecto == opcion;
}

class PreguntaNivel extends Pregunta {
  const PreguntaNivel(
    String texto,
    List<String> opciones,
    int correcta,
    this.explicacion,
  ) : super(texto: texto, opciones: opciones, indiceCorrecto: correcta);
  final String explicacion;
}
