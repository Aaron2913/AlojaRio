class MisionSauces {
  const MisionSauces({
    required this.nivel,
    required this.titulo,
    required this.descripcion,
    required this.preguntas,
  });

  final int nivel;
  final String titulo;
  final String descripcion;
  final List<DesafioSauces> preguntas;
  String get actividadId => 'sauces_norte_nivel_$nivel';
}

class DesafioSauces {
  const DesafioSauces({
    required this.situacion,
    required this.opciones,
    required this.correcta,
    required this.explicacion,
  });

  final String situacion;
  final List<String> opciones;
  final int correcta;
  final String explicacion;
}
