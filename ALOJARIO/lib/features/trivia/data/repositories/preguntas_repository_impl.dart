import '../../domain/entities/pregunta.dart';
import '../../domain/repositories/preguntas_repository.dart';
import '../datasources/preguntas_local_datasource.dart';

class PreguntasRepositoryImpl implements PreguntasRepository {
  const PreguntasRepositoryImpl(this.datasource);
  final PreguntasLocalDataSource datasource;
  @override
  List<Pregunta> obtenerTodas() =>
      datasource.obtener().map((p) => p.toEntity()).toList(growable: false);
}
