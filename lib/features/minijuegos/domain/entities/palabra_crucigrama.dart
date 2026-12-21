import 'dart:ui' show Color;

class PalabraCrucigrama {
  const PalabraCrucigrama(
    this.texto,
    this.pista,
    this.fila,
    this.columna,
    this.horizontal,
    this.color,
  );
  final String texto, pista;
  final int fila, columna;
  final bool horizontal;
  final Color color;
}
