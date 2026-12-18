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
    final filas = SopaLetrasLocalDataSource.filas;
    final metas = SopaLetrasLocalDataSource.objetivos;
    expect(metas.length, 3);
    for (final palabra in metas) {
      final texto = palabra.posiciones
          .map((i) => filas[i ~/ 5][i % 5])
          .join()
          .replaceAll('Í', 'I');
      expect(texto, palabra.texto.replaceAll('Í', 'I'));
      for (int i = 1; i < palabra.posiciones.length; i++) {
        expect(
          validar(
            palabra.posiciones.take(i).toList(),
            palabra.posiciones[i],
            columnas: 5,
          ),
          isTrue,
        );
      }
    }
  });

  test('Los cinco niveles caben y recorren las ocho direcciones', () {
    final direcciones = <String>{};
    expect(SopaLetrasLocalDataSource.niveles.length, 5);
    for (final nivel in SopaLetrasLocalDataSource.niveles) {
      expect(nivel.filas.length, nivel.tamano);
      for (final palabra in nivel.objetivos) {
        final texto = palabra.posiciones
            .map((i) => nivel.filas[i ~/ nivel.tamano][i % nivel.tamano])
            .join();
        expect(texto, normalizarPalabra(palabra.texto));
        if (palabra.posiciones.length > 1) {
          final a = palabra.posiciones[0];
          final b = palabra.posiciones[1];
          final dy = b ~/ nivel.tamano - a ~/ nivel.tamano;
          final dx = b % nivel.tamano - a % nivel.tamano;
          direcciones.add('$dy,$dx');
        }
      }
    }
    expect(
      direcciones,
      containsAll(<String>{
        '0,1',
        '0,-1',
        '1,0',
        '-1,0',
        '1,1',
        '-1,1',
        '-1,-1',
        '1,-1',
      }),
    );
  });

  test(
    'Acepta una palabra en ambos sentidos y rechaza intentos incorrectos',
    () {
      const validarPalabra = ValidarPalabraSopa();
      final objetivo = SopaLetrasLocalDataSource.niveles[2].objetivos.first;
      expect(
        validarPalabra(
          objetivo.posiciones,
          SopaLetrasLocalDataSource.niveles[2].objetivos,
          {},
        ),
        objetivo,
      );
      expect(
        validarPalabra(
          objetivo.posiciones.reversed.toList(),
          SopaLetrasLocalDataSource.niveles[2].objetivos,
          {},
        ),
        objetivo,
      );
      expect(
        validarPalabra(
          [0, 1],
          SopaLetrasLocalDataSource.niveles[2].objetivos,
          {},
        ),
        isNull,
      );
    },
  );

  test('acepta cualquiera de dos apariciones reales de la misma palabra', () {
    const validarPalabra = ValidarPalabraSopa();
    const filas = ['RIOXX', 'XXXXX', 'XXOIR', 'XXXXX', 'XXXXX'];
    final objetivo = SopaLetrasLocalDataSource.niveles.first.objetivos
        .firstWhere((palabra) => palabra.texto == 'RÍO');

    expect(
      validarPalabra([0, 1, 2], [objetivo], {}, filas: filas, columnas: 5),
      objetivo,
    );
    expect(
      validarPalabra([14, 13, 12], [objetivo], {}, filas: filas, columnas: 5),
      objetivo,
    );
    expect(
      validarPalabra([0, 1, 2], [objetivo], {'RÍO'}, filas: filas, columnas: 5),
      isNull,
    );
  });
}
