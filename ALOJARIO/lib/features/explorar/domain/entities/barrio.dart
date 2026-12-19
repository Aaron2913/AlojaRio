/// Un sector de Loja con su historia resumida para niñas y niños.
/// No contiene información del jugador: el contenido es educativo y local.
class Barrio {
  const Barrio({
    required this.id,
    required this.zonaId,
    required this.nombre,
    required this.rio,
    required this.foto,
    required this.paginaFuente,
    required this.resumen,
    required this.escenas,
    required this.pregunta,
    required this.respuestaCorrecta,
    required this.explicacion,
    required this.juego,
  });
  final String id;
  final int zonaId;
  final String nombre;
  final String rio;
  final String foto;
  final int paginaFuente;
  final String resumen;
  final List<EscenaBarrio> escenas;
  final String pregunta;
  final bool respuestaCorrecta;
  final String explicacion;

  /// Identificador de un juego que ya existe en ALOJARIO.
  final String juego;
}

class EscenaBarrio {
  const EscenaBarrio(this.emoji, this.titulo, this.texto);
  final String emoji;
  final String titulo;
  final String texto;
}
