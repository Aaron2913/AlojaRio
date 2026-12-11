/// Regla de dominio compartida por los recorridos con niveles consecutivos.
/// Un nivel queda disponible si es el primero o si el anterior fue confirmado.
class ReglasDesbloqueoNivel {
  const ReglasDesbloqueoNivel();

  bool estaDesbloqueado({
    required int nivel,
    required String prefijoActividad,
    required bool Function(String actividadId) estaCompletada,
  }) {
    if (nivel < 1) return false;
    return nivel == 1 ||
        estaCompletada('${prefijoActividad}_nivel_${nivel - 1}');
  }
}
