import '../repositories/jugador_repository.dart';

class RegistrarResultado {
  const RegistrarResultado(this.repository);
  final JugadorRepository repository;

  void trivia(int puntaje) {
    if (puntaje < 0 || puntaje > 5) throw ArgumentError('Puntaje inválido.');
    final jugador = repository.obtener();
    if (jugador == null) return;
    repository.guardar(
      jugador.copyWith(
        ultimoPuntaje: puntaje,
        mejorPuntaje: puntaje > jugador.mejorPuntaje
            ? puntaje
            : jugador.mejorPuntaje,
      ),
    );
  }

  void mision() {
    final jugador = repository.obtener();
    if (jugador == null) return;
    repository.guardar(jugador.copyWith(misionCompletada: true));
  }
}
