import 'package:alojario/features/trivia/domain/entities/pregunta.dart';
import 'package:alojario/features/catalogo/data/contenido_demo.dart';
import '../models/pregunta_model.dart';

class PreguntasLocalDataSource {
  const PreguntasLocalDataSource([this._datos]);
  final List<Pregunta>? _datos;
  List<Pregunta> obtener() =>
      _datos ?? construir(leerEdicionDemo()['clasica'] as List);
  static List<Pregunta> construir(List datos) => [
    for (final p in datos) PreguntaModel.desdeLista(p as List),
  ];
}
