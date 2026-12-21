/// Un sector de Loja con su historia resumida para niñas y niños.
/// No contiene información del jugador: el contenido se carga desde el catálogo educativo.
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

  // Un barrio puede estar en la confluencia de dos ríos.
  Iterable<String> get rios => rio
      .split(RegExp(r'\s+y\s+', caseSensitive: false))
      .map((s) => s.trim())
      .where((s) => s.isNotEmpty && s.toLowerCase() != 'afluentes');
  final String? foto;

  static bool rutaValida(String id, Object? ruta) =>
      ruta is String &&
      ruta.startsWith('$id-') &&
      RegExp(r'^[a-z0-9_]+-[a-f0-9]{64}\.jpg$').hasMatch(ruta);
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
