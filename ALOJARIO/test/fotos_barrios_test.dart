import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:alojario/features/explorar/data/fotos_barrios.dart';
import 'package:alojario/features/explorar/domain/entities/barrio.dart';
import 'package:alojario/features/explorar/presentation/widgets/foto_barrio.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures/catalogo.dart';

Barrio _barrio(Object? foto) {
  final datos = catalogoDePrueba();
  final barrios = datos['content']['barrios'] as List;
  barrios.singleWhere((b) => b['id'] == 'jipiro')['foto'] = foto;
  return CatalogoJuego.desdeServidor(
    datos,
  ).barrios.singleWhere((b) => b.id == 'jipiro');
}

void main() {
  final bytes = File('assets/imagenes/barrios/jipiro.jpg').readAsBytesSync();
  final ruta = 'jipiro-${sha256.convert(bytes)}.jpg';
  final barrio = _barrio(ruta);

  test('El catálogo remoto descarta rutas ajenas, locales o sin publicar', () {
    expect(barrio.foto, ruta);
    for (final valor in [
      null,
      true,
      'https://ejemplo.com/$ruta',
      '../$ruta',
      'assets/imagenes/barrios/jipiro.jpg',
      ruta.replaceFirst('jipiro', 'comil'),
      '$ruta?x=1',
      '$ruta.exe',
      'jipiro.jpg',
    ]) {
      expect(_barrio(valor).foto, isNull);
    }
    expect(CatalogoJuego.demo.barrios.first.foto, startsWith('assets/'));
  });

  test('Se leen por bloques las 13 fotos de la edición inicial', () async {
    final datos = catalogoDePrueba();
    for (final b in datos['content']['barrios']) {
      final foto = File(b['foto']).readAsBytesSync();
      final nombre = "${b['id']}-${sha256.convert(foto)}.jpg";
      b['foto'] = nombre;
      final actual = CatalogoJuego.desdeServidor(
        datos,
      ).barrios.singleWhere((e) => e.id == b['id']);
      final salida = await FotosBarrios.descargar(actual, (path) {
        expect(path, nombre);
        return Stream.fromIterable([foto.sublist(0, 2), foto.sublist(2)]);
      });
      expect(salida, foto);
    }
  });

  test(
    'Corta el exceso de tamaño y detecta sustitución, tipo o datos dañados',
    () async {
      for (final dato in [
        Uint8List(0),
        Uint8List(10),
        Uint8List.fromList([255, 216, 255, 217]),
        Uint8List.fromList(bytes)..[20] ^= 1,
      ]) {
        await expectLater(
          FotosBarrios.descargar(barrio, (_) => Stream.value(dato)),
          throwsFormatException,
        );
      }
      await expectLater(
        FotosBarrios.descargar(
          barrio,
          (_) => Stream.fromIterable([
            Uint8List(FotosBarrios.maximo),
            Uint8List(1),
          ]),
        ),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'motivo',
            contains('grande'),
          ),
        ),
      );
      await expectLater(
        FotosBarrios.descargar(
          _barrio(null),
          (_) => throw StateError('no abrir'),
        ),
        throwsFormatException,
      );
    },
  );

  testWidgets('Sin foto hay un marcador y no se consulta la red', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FotoBarrio(
            _barrio(null),
            height: 75,
            width: 92,
            descargar: (_) => fail('sin referencia'),
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.landscape_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets(
    'Error recuperable, reintento y cambio de foto sin mostrar la anterior',
    (t) async {
      var llamadas = 0;
      final pendiente = Completer<Uint8List>();
      Future<Uint8List> cargar(Barrio b) async {
        llamadas++;
        if (llamadas == 1) throw Exception('detalle interno');
        if (llamadas == 2) return bytes;
        return pendiente.future;
      }

      Widget vista(Barrio b) => MaterialApp(
        home: Scaffold(body: FotoBarrio(b, height: 142, descargar: cargar)),
      );
      await t.pumpWidget(vista(barrio));
      await t.pumpAndSettle();
      expect(find.textContaining('interno'), findsNothing);
      expect(find.textContaining('No se cargó la foto'), findsOneWidget);
      await t.tap(find.byIcon(Icons.refresh_rounded));
      await t.pump();
      await t.pump();
      final foto = t.widget<Image>(find.byType(Image));
      expect((foto.image as MemoryImage).bytes, same(bytes));
      await t.pumpWidget(vista(barrio));
      expect(llamadas, 2);
      await t.pumpWidget(vista(_barrio('jipiro-${'b' * 64}.jpg')));
      expect(llamadas, 3);
      expect(find.byType(Image), findsNothing);
      await t.pumpWidget(vista(_barrio(null)));
      pendiente.complete(bytes);
      await t.pumpAndSettle();
      expect(find.byType(Image), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
}
