import '../entities/pregunta.dart';
import '../repositories/preguntas_repository.dart';

class ObtenerPreguntas {
  const ObtenerPreguntas(this.repository);
  final PreguntasRepository repository;
  List<Pregunta> call() => repository.obtenerTodas();
}
