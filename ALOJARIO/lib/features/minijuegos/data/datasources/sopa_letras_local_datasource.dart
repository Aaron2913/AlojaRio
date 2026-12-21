import 'package:alojario/features/catalogo/data/contenido_demo.dart';
import '../../domain/entities/palabra_oculta.dart';
import '../../domain/usecases/validar_trayecto_letras.dart';

/// Construcción compartida por el catálogo remoto y la demostración.
abstract final class SopaLetrasLocalDataSource {
  static final niveles = construir(leerEdicionDemo()['sopa'] as List);

  static List<NivelSopaLetras> construir(List datos) => [
    for (final (indice, fila) in datos.indexed)
      _crearNivel(indice + 1, fila as List),
  ];

  static NivelSopaLetras _crearNivel(int numero, List datos) {
    final tamano = datos[1] as int;
    final palabras = datos[3] as List;
    if (datos[0] != numero || tamano < 3 || tamano > 16 || palabras.isEmpty) {
      throw const FormatException('Tablero inválido');
    }
    return _crear(numero, tamano, datos[2] as String, [
      for (final p in palabras)
        _Ubicacion(
          p[0] as String,
          p[1] as int,
          p[2] as int,
          p[3] as int,
          p[4] as int,
        ),
    ]);
  }

  static List<String> get filas => niveles.first.filas;
  static List<PalabraOculta> get objetivos => niveles.first.objetivos;
  static NivelSopaLetras porNumero(int numero) =>
      niveles.firstWhere((nivel) => nivel.numero == numero);

  static NivelSopaLetras _crear(
    int numero,
    int tamano,
    String descripcion,
    List<_Ubicacion> ubicaciones,
  ) {
    const relleno = 'AGUALOJARIOZAMORANATURALEZACUIDARECICLAR';
    final tablero = List.generate(tamano, (_) => List.filled(tamano, ''));
    final objetivos = <PalabraOculta>[];
    for (final ubicacion in ubicaciones) {
      final letras = normalizarPalabra(ubicacion.texto).split('');
      if (letras.isEmpty ||
          ubicacion.dx.abs() > 1 ||
          ubicacion.dy.abs() > 1 ||
          (ubicacion.dx == 0 && ubicacion.dy == 0)) {
        throw const FormatException('Trayecto inválido');
      }
      final posiciones = <int>[];
      for (var i = 0; i < letras.length; i++) {
        final fila = ubicacion.fila + ubicacion.dy * i;
        final columna = ubicacion.columna + ubicacion.dx * i;
        if (fila < 0 || fila >= tamano || columna < 0 || columna >= tamano) {
          throw StateError(
            '${ubicacion.texto} sale del tablero del nivel $numero',
          );
        }
        final existente = tablero[fila][columna];
        if (existente.isNotEmpty && existente != letras[i]) {
          throw StateError('Cruce inválido en ${ubicacion.texto}');
        }
        tablero[fila][columna] = letras[i];
        posiciones.add(fila * tamano + columna);
      }
      objetivos.add(PalabraOculta(ubicacion.texto, posiciones));
    }
    var cursor = numero * 7;
    for (var fila = 0; fila < tamano; fila++) {
      for (var columna = 0; columna < tamano; columna++) {
        if (tablero[fila][columna].isEmpty) {
          tablero[fila][columna] = relleno[cursor++ % relleno.length];
        }
      }
    }
    return NivelSopaLetras(
      numero: numero,
      filas: tablero.map((fila) => fila.join()).toList(growable: false),
      objetivos: objetivos,
      descripcion: descripcion,
    );
  }
}

class _Ubicacion {
  const _Ubicacion(this.texto, this.fila, this.columna, this.dy, this.dx);
  final String texto;
  final int fila, columna, dy, dx;
}
