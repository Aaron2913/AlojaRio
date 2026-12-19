import '../progression_niveles.dart';

/// Modelo de dominio: una palabra buscada y su recorrido en la cuadrícula.
/// No importa Flutter: sirve tanto para pruebas como para cualquier interfaz.
class PalabraOculta {
  const PalabraOculta(this.texto, this.posiciones);
  final String texto;
  final List<int> posiciones;
}

class NivelSopaLetras {
  const NivelSopaLetras({
    required this.numero,
    required this.filas,
    required this.objetivos,
    required this.descripcion,
  });
  final int numero;
  final List<String> filas;
  final List<PalabraOculta> objetivos;
  final String descripcion;
  int get tamano => filas.length;
  String get actividadId => JuegoNivel.sopa.actividad(numero);
}
