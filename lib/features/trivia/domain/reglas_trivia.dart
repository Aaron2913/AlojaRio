import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';

abstract final class ReglasTrivia {
  static const clasica = 5;
  static const porNivel = [5, 6, 7, 8, 10];
  static const minimo = 2;

  static bool validaClasica(int puntos) => puntos >= 0 && puntos <= clasica;

  static bool aprobada(int nivel, int? puntos) =>
      nivel >= 1 &&
      nivel <= porNivel.length &&
      puntos != null &&
      puntos >= minimo &&
      puntos <= porNivel[nivel - 1];

  static bool recordValido(String actividad, int puntos) {
    for (int n = 1; n <= porNivel.length; n++) {
      if (actividad == JuegoNivel.trivia.actividad(n)) {
        return aprobada(n, puntos);
      }
    }
    return false;
  }
}
