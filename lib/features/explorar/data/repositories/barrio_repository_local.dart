import 'package:alojario/features/catalogo/data/contenido_demo.dart';
import '../../domain/entities/barrio.dart';
import '../../domain/repositories/barrio_repository.dart';

class BarrioRepositoryLocal implements BarrioRepository {
  const BarrioRepositoryLocal([this._datos]);
  final List<Barrio>? _datos;
  static final _demo = leerBarrios(
    leerEdicionDemo()['barrios'] as List,
    demo: true,
  );
  List<Barrio> get barrios => _datos ?? _demo;

  static List<Barrio> leerBarrios(List datos, {bool demo = false}) => [
    for (final b in datos)
      Barrio(
        id: b['id'] as String,
        zonaId: b['zonaId'] as int,
        nombre: b['nombre'] as String,
        rio: b['rio'] as String,
        foto: demo
            ? 'assets/imagenes/barrios/${b['id']}.jpg'
            : Barrio.rutaValida(b['id'], b['foto'])
            ? b['foto'] as String
            : null,
        paginaFuente: b['paginaFuente'] as int,
        resumen: b['resumen'] as String,
        escenas: [
          for (final escena in b['escenas'] as List)
            EscenaBarrio(
              escena[0] as String,
              escena[1] as String,
              escena[2] as String,
            ),
        ],
        pregunta: b['pregunta'] as String,
        respuestaCorrecta: b['respuestaCorrecta'] as bool,
        explicacion: b['explicacion'] as String,
        juego: b['juego'] as String,
      ),
  ];

  @override
  List<Barrio> porZona(int zonaId) =>
      List.unmodifiable(barrios.where((b) => b.zonaId == zonaId));
  @override
  Barrio obtener(String id) => barrios.firstWhere((b) => b.id == id);
}
