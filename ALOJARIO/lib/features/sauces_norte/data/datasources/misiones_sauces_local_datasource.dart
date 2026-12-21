import 'package:alojario/features/catalogo/data/contenido_demo.dart';
import '../../domain/entities/mision_sauces.dart';

abstract final class MisionesSaucesLocalDataSource {
  static final niveles = construir(leerEdicionDemo()['sauces'] as List);

  static List<MisionSauces> construir(List datos) => [
    for (final m in datos)
      MisionSauces(
        nivel: m['nivel'] as int,
        titulo: m['titulo'] as String,
        descripcion: m['descripcion'] as String,
        preguntas: [
          for (final p in m['preguntas'] as List)
            DesafioSauces(
              situacion: p['situacion'] as String,
              opciones: List<String>.from(p['opciones'] as List),
              correcta: p['correcta'] as int,
              explicacion: p['explicacion'] as String,
            ),
        ],
      ),
  ];
}
