import '../entities/jugador.dart';

/// Calcula el saldo de DEMO antes de persistir el perfil completo.
abstract final class OtorgarGotitas {
  static Jugador acreditar(Jugador jugador, String actividad, int cantidad) {
    if (actividad.trim().isEmpty || cantidad <= 0) {
      throw ArgumentError('Recompensa inválida');
    }
    if (jugador.cobro(actividad)) return jugador;
    return jugador.copyWith(
      gotitas: jugador.gotitas + cantidad,
      puntosLiga: jugador.puntosLiga + cantidad,
      estrellas: jugador.estrellas + 1,
      recompensasCobradas: [...jugador.recompensasCobradas, actividad],
    );
  }
}
