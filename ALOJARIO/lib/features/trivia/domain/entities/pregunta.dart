class Pregunta {
  const Pregunta({
    required this.texto,
    required this.opciones,
    required this.indiceCorrecto,
  });
  final String texto;
  final List<String> opciones;
  final int indiceCorrecto;
  bool esCorrecta(int opcion) => indiceCorrecto == opcion;
}
