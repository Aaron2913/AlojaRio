import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/minijuegos/domain/usecases/validar_trayecto_letras.dart';
import 'package:alojario/features/minijuegos/data/datasources/sopa_letras_local_datasource.dart';

void main() {
  const validar = ValidarTrayectoLetras();

  test('No permite saltar casillas ni cambiar de dirección', () {
    expect(validar([], 0, columnas: 5), isTrue);
    expect(validar([0], 1, columnas: 5), isTrue);
    expect(validar([0, 1], 2, columnas: 5), isTrue);
    expect(validar([0, 1], 6, columnas: 5), isFalse);
    expect(validar([0, 1], 1, columnas: 5), isFalse);
    expect(validar([0], 9, columnas: 5), isFalse);
  });

  test('Las cinco palabras corresponden a casillas del tablero', () {
    const filas = SopaLetrasLocalDataSource.filas;
    final metas = SopaLetrasLocalDataSource.objetivos;
    expect(metas.length, 5);
    for (final palabra in metas) {
      final texto = palabra.posiciones
        .map((i) => filas[i ~/ 5][i % 5]).join().replaceAll('Í', 'I');
      expect(texto, palabra.texto.replaceAll('Í', 'I'));
      for (int i = 1; i < palabra.posiciones.length; i++) {
        expect(validar(palabra.posiciones.take(i).toList(),
          palabra.posiciones[i], columnas: 5), isTrue);
      }
    }
  });
}
