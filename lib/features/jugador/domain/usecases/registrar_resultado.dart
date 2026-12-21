import 'package:alojario/features/trivia/domain/reglas_trivia.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import '../entities/resultado_actividad.dart';
import '../repositories/jugador_repository.dart';

class RegistrarResultado {
  const RegistrarResultado(this.repository);
  final JugadorRepository repository;

  Future<ResultadoActividad> trivia(int puntaje) async {
    if (!ReglasTrivia.validaClasica(puntaje)) {
      throw ArgumentError('Puntaje inválido.');
    }
    return repository.completarActividad(
      ProgressionNiveles.triviaClasica,
      puntaje: puntaje,
      premioLocal: repository.enNube
          ? 0
          : ProgressionNiveles.premioTriviaClasica,
    );
  }
}
