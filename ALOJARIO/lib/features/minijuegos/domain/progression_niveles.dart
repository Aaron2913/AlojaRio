import 'usecases/reglas_desbloqueo_nivel.dart';

/// Identificadores que se guardan en el perfil y en player_activities.
enum JuegoNivel {
  limpieza('limpia_rio'),
  mito('mito_verdad'),
  memoria('memoria'),
  sopa('sopa_letras', extra: 5),
  crucigrama('crucigrama'),
  clasificacion('clasifica'),
  trivia('trivia'),
  sauces('sauces_norte', extra: 10);

  const JuegoNivel(this.prefijo, {this.extra = 0});
  final String prefijo;
  final int extra;

  String actividad(int nivel) {
    ProgressionNiveles.validar(nivel);
    return '${prefijo}_nivel_$nivel';
  }

  String get titulo => switch (this) {
    limpieza => 'Limpia el río',
    mito => 'Mito o verdad',
    memoria => 'Memoria',
    sopa => 'Sopa de letras',
    crucigrama => 'Crucigrama',
    clasificacion => 'Clasifica residuos',
    trivia => 'Trivia del agua',
    sauces => 'Guardianes de Sauces Norte',
  };

  int premio(int nivel) => ProgressionNiveles.reward(nivel) + extra;

  int siguiente(Iterable<String> completadas) =>
      ProgressionNiveles.siguienteNivel(completadas, prefijo);

  bool disponible(int nivel, Iterable<String> completadas) {
    ProgressionNiveles.validar(nivel);
    return const ReglasDesbloqueoNivel().estaDesbloqueado(
      nivel: nivel,
      prefijoActividad: prefijo,
      estaCompletada: completadas.contains,
    );
  }
}

abstract final class ProgressionNiveles {
  static const maximo = 5;

  static String dificultad(int nivel) {
    validar(nivel);
    return const [
      'Inicial',
      'Fácil',
      'Intermedio',
      'Avanzado',
      'Experto',
    ][nivel - 1];
  }

  static const misionAnterior = 'limpiar_rio';
  // Los identificadores históricos equivalen al primer nivel para contar
  // logros y premios. El desbloqueo sigue exigiendo el nivel actual en SQL.
  static const _anteriores = {
    misionAnterior: JuegoNivel.limpieza,
    'memoria_parejas': JuegoNivel.memoria,
    'mito_verdad': JuegoNivel.mito,
    'clasifica_residuos': JuegoNivel.clasificacion,
    'crucigrama': JuegoNivel.crucigrama,
    'sopa_letras': JuegoNivel.sopa,
  };

  static String equivalente(String id) => _anteriores[id]?.actividad(1) ?? id;

  static bool cobrada(String id, Iterable<String> cobradas) =>
      cobradas.map(equivalente).contains(equivalente(id));

  static const triviaClasica = 'trivia_agua';
  static const premioTriviaClasica = 30;

  static void validar(int nivel) {
    RangeError.checkValueInInterval(nivel, 1, maximo, 'nivel');
  }

  static int reward(int nivel) {
    validar(nivel);
    return 5 + nivel * 5;
  }

  static int siguienteNivel(Iterable<String> completados, String juego) {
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
