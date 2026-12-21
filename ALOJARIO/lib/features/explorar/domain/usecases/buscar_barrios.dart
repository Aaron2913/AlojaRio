import 'package:alojario/features/jugador/domain/entities/jugador.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import '../entities/barrio.dart';

enum AvanceHistoria {
  pendiente('Por empezar'),
  enCurso('En curso'),
  completada('Completada');

  const AvanceHistoria(this.etiqueta);
  final String etiqueta;
}

class FiltrosBarrios {
  const FiltrosBarrios({this.zona, this.rio, this.juego, this.avance});
  final int? zona;
  final String? rio;
  final String? juego;
  final AvanceHistoria? avance;
  bool get activos =>
      zona != null || rio != null || juego != null || avance != null;
}

/// Trabaja con la edición publicada y el perfil actual. Mantiene el orden
/// de las historias definido en el catálogo sin modificar los datos originales.
class BuscarBarrios {
  const BuscarBarrios(this.barrios, this.jugador);
  final List<Barrio> barrios;
  final Jugador? jugador;

  static String zona(int id) => switch (id) {
    1 => 'Zona Sur',
    2 => 'Zona Centro',
    3 => 'Zona Norte',
    _ => 'Zona $id',
  };
  static String juego(String id) => switch (id) {
    'clasifica' => JuegoNivel.clasificacion.titulo,
    'tebaida' => 'Retos de La Tebaida',
    'mito' => JuegoNivel.mito.titulo,
    'sopa' => JuegoNivel.sopa.titulo,
    'memoria' => JuegoNivel.memoria.titulo,
    'niveles' => JuegoNivel.trivia.titulo,
    _ => id,
  };

  List<int> get zonas => barrios.map((b) => b.zonaId).toSet().toList()..sort();
  List<String> get rios =>
      barrios.expand((b) => b.rios).toSet().toList()..sort();
  List<String> get juegos =>
      barrios.map((b) => b.juego).toSet().toList()
        ..sort((a, b) => juego(a).compareTo(juego(b)));

  AvanceHistoria avance(Barrio b) {
    final id = 'historia_${b.id}';
    if (jugador?.retosCompletados.contains(id) ?? false) {
      return AvanceHistoria.completada;
    }
    if (jugador?.pasosMapa[id]?.isNotEmpty ?? false) {
      return AvanceHistoria.enCurso;
    }
    return AvanceHistoria.pendiente;
  }

  static String _normalizar(String texto) => texto
      .toLowerCase()
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll(RegExp('[úü]'), 'u')
      .replaceAll(RegExp('[\u0301\u0308]'), '')
      .trim();

  List<Barrio> buscar(String texto, FiltrosBarrios filtros) {
    final palabras = _normalizar(texto).split(RegExp(r'\s+'));
    return barrios
        .where((b) {
          if (filtros.zona != null && filtros.zona != b.zonaId) return false;
          if (filtros.rio != null && !b.rios.contains(filtros.rio)) {
            return false;
          }
          if (filtros.juego != null && filtros.juego != b.juego) return false;
          if (filtros.avance != null && filtros.avance != avance(b)) {
            return false;
          }
          final ficha = _normalizar(
            '${b.nombre} ${zona(b.zonaId)} río ${b.rio} ${juego(b.juego)}',
          );
          return palabras.every(ficha.contains);
        })
        .toList(growable: false);
  }
}
