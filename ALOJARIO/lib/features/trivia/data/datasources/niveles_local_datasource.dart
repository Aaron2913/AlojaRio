import 'package:alojario/features/trivia/domain/entities/pregunta.dart';
import 'package:alojario/features/catalogo/data/contenido_demo.dart';

abstract final class NivelesLocalDataSource {
  static final niveles = construir(leerEdicionDemo()['trivia'] as List);
  static List<List<PreguntaNivel>> construir(List datos) => [
    for (final nivel in datos)
      [
        for (final p in nivel as List)
          PreguntaNivel(
            p[0] as String,
            List<String>.from(p[1] as List),
            p[2] as int,
            p[3] as String,
          ),
      ],
  ];
}
