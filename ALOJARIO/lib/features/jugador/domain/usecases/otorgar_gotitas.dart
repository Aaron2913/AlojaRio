import '../repositories/jugador_repository.dart';

abstract final class PremiosGotitas {
  static const limpiarRio = 30;
  static const triviaAgua = 30;
  static const mitoVerdad = 40;
  static const memoria = 25;
  static const sopa = 20;
  static const crucigrama = 30;
  static const clasifica = 40;
  static const retoSector = 30;
}

/// Impide duplicar premios incluso después de reiniciar la aplicación.
class OtorgarGotitas {
  const OtorgarGotitas(this.repository);
  final JugadorRepository repository;

  bool call({required String actividad, required int cantidad}) {
    if (actividad.trim().isEmpty || cantidad <= 0) {
      throw ArgumentError('Recompensa inválida');
    }
    final jugador = repository.obtener();
    if (jugador == null || jugador.recompensasCobradas.contains(actividad)) {
      return false;
    }
    repository.guardar(
      jugador.copyWith(
        gotitas: jugador.gotitas + cantidad,
        puntosLiga: jugador.puntosLiga + cantidad,
        estrellas: jugador.estrellas + 1,
        recompensasCobradas: [...jugador.recompensasCobradas, actividad],
      ),
    );
    return true;
  }
}
