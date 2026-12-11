abstract final class ProgressionNiveles {
  static const maximo = 5;

  static int reward(int nivel) => 5 + nivel * 5;

  static int siguienteNivel(Set<String> completados, String juego) {
    for (int nivel = 1; nivel <= maximo; nivel++) {
      if (!completados.contains('${juego}_nivel_$nivel')) return nivel;
    }
    return maximo;
  }

  static String? siguienteDesbloqueado(
    Set<String> completados,
    String juego,
    int nivel,
  ) {
    if (nivel >= maximo || !completados.contains('${juego}_nivel_$nivel')) {
      return null;
    }
    return '${juego}_nivel_${nivel + 1}';
  }
}
