import '../entities/jugador.dart';
import '../repositories/jugador_repository.dart';

/// Impide duplicar premios incluso después de reiniciar la aplicación.
class OtorgarGotitas {
  const OtorgarGotitas(this.repository);
  final JugadorRepository repository;

  bool call({required String actividad, required int cantidad}) {
    if (actividad.trim().isEmpty || cantidad <= 0) {
      throw ArgumentError('Recompensa inválida');
    }
    final jugador = repository.obtener();
    if (jugador == null || jugador.cobro(actividad)) {
      return false;
    }
    repository.guardar(acreditar(jugador, actividad, cantidad));
    return true;
  }

  static Jugador acreditar(Jugador jugador, String actividad, int cantidad) =>
      jugador.copyWith(
        gotitas: jugador.gotitas + cantidad,
        puntosLiga: jugador.puntosLiga + cantidad,
        estrellas: jugador.estrellas + 1,
        recompensasCobradas: [...jugador.recompensasCobradas, actividad],
      );
}
