import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import '../entities/resultado_actividad.dart';
import '../repositories/jugador_repository.dart';

class RegistrarResultado {
  const RegistrarResultado(this.repository);
  final JugadorRepository repository;

  Future<ResultadoActividad> trivia(int puntaje) async {
    if (puntaje < 0 || puntaje > 5) throw ArgumentError('Puntaje inválido.');
    return repository.completarActividad(
      ProgressionNiveles.triviaClasica,
      puntaje: puntaje,
      premioLocal: ProgressionNiveles.premioTriviaClasica,
    );
  }
}
