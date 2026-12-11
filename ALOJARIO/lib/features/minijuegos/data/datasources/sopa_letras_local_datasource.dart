import '../../domain/entities/palabra_oculta.dart';
import '../../domain/usecases/validar_trayecto_letras.dart';

/// Catálogo local. La construcción valida límites y cruces.
abstract final class SopaLetrasLocalDataSource {
  static final niveles = <NivelSopaLetras>[
    _crear(1, 5, 'Palabras cortas horizontales', const [
      _Ubicacion('AGUA', 0, 0, 0, 1),
      _Ubicacion('LOJA', 2, 1, 0, 1),
      _Ubicacion('RÍO', 4, 2, 0, 1),
    ]),
    _crear(2, 7, 'Horizontales y verticales', const [
      _Ubicacion('GOTI', 0, 0, 0, 1),
      _Ubicacion('TUGA', 2, 1, 0, 1),
      _Ubicacion('COLI', 0, 6, 1, 0),
      _Ubicacion('AGUA', 3, 4, 1, 0),
    ]),
    _crear(3, 9, 'También aparecen diagonales', const [
      _Ubicacion('ZAMORA', 0, 0, 0, 1),
      _Ubicacion('RÍO', 1, 8, 1, 0),
      _Ubicacion('FAUNA', 2, 0, 1, 1),
      _Ubicacion('FLORA', 8, 1, -1, 1),
      _Ubicacion('LIMPIO', 3, 7, 0, -1),
    ]),
    _crear(4, 10, 'Palabras largas y direcciones inversas', const [
      _Ubicacion('MALACATOS', 0, 9, 0, -1),
      _Ubicacion('RECICLAR', 9, 0, -1, 0),
      _Ubicacion('RESIDUOS', 9, 9, -1, -1),
      _Ubicacion('CUIDAR', 2, 1, 1, 1),
      _Ubicacion('BOSQUE', 1, 9, 0, -1),
    ]),
    _crear(5, 12, 'Todas las direcciones', const [
      _Ubicacion('BIODIVERSO', 0, 0, 0, 1),
      _Ubicacion('CONTAMINAR', 11, 11, 0, -1),
      _Ubicacion('NATURALEZA', 1, 0, 1, 1),
      _Ubicacion('CONSERVAR', 10, 0, -1, 1),
      _Ubicacion('ECOSISTEMA', 0, 11, 1, 0),
      _Ubicacion('VIDA', 1, 10, 1, -1),
    ]),
  ];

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
