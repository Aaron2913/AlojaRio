/// Datos educativos de una zona, sin depender de widgets ni de Supabase.
class EscenaZona {
  const EscenaZona({
    required this.emoji,
    required this.titulo,
    required this.texto,
  });

  final String emoji;
  final String titulo;
  final String texto;
}

class HistoriaZona {
  const HistoriaZona({
    required this.id,
    required this.nombre,
    required this.subtitulo,
    required this.escenas,
    required this.pregunta,
    required this.respuestaCorrecta,
    required this.explicacion,
  });

  final int id;
  final String nombre;
  final String subtitulo;
  final List<EscenaZona> escenas;
  final String pregunta;
  final bool respuestaCorrecta;
  final String explicacion;
}
