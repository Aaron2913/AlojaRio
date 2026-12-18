import '../entities/jugador.dart';
import '../repositories/jugador_repository.dart';

class GuardarJugador {
  const GuardarJugador(this.repository);
  final JugadorRepository repository;

  void call({required String nombre, required String personaje}) {
    final limpio = nombre.trim();
    if (limpio.isEmpty) throw ArgumentError('El nombre no puede estar vacío.');
    final anterior = repository.obtener();
    repository.guardar(
      Jugador(
        nombre: limpio,
        personaje: personaje,
        ultimoPuntaje: anterior?.ultimoPuntaje ?? -1,
        mejorPuntaje: anterior?.mejorPuntaje ?? -1,
        misionCompletada: anterior?.misionCompletada ?? false,
        gotitas: anterior?.gotitas ?? 0,
        recompensasCobradas: List.unmodifiable(
          anterior?.recompensasCobradas ?? const <String>[],
        ),
      ),
    );
  }
}
