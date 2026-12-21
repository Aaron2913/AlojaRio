/// Regla de dominio compartida por los recorridos con niveles consecutivos.
/// Se puede repetir un nivel confirmado. Para avanzar deben estar acreditados
/// todos los niveles anteriores del mismo juego.
class ReglasDesbloqueoNivel {
  const ReglasDesbloqueoNivel();

  bool estaDesbloqueado({
    required int nivel,
    required String prefijoActividad,
    required bool Function(String actividadId) estaCompletada,
  }) {
    if (nivel < 1) return false;
    if (estaCompletada('${prefijoActividad}_nivel_$nivel')) return true;
    for (var anterior = 1; anterior < nivel; anterior++) {
      if (!estaCompletada('${prefijoActividad}_nivel_$anterior')) return false;
    }
    return true;
  }
}
