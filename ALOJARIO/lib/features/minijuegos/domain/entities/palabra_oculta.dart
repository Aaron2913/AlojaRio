/// Modelo de dominio: una palabra buscada y su recorrido en la cuadrícula.
/// No importa Flutter: sirve tanto para pruebas como para cualquier interfaz.
class PalabraOculta {
  const PalabraOculta(this.texto, this.posiciones);
  final String texto;
  final List<int> posiciones;
}
