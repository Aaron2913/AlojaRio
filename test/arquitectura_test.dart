import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final raiz = Directory('lib').absolute.uri;
  final directiva = RegExp(
    r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
    multiLine: true,
  );
  final dependencias = <String, Set<String>>{};
  for (final archivo in Directory(
    'lib',
  ).listSync(recursive: true).whereType<File>()) {
    if (!archivo.path.endsWith('.dart')) continue;
    final uri = archivo.absolute.uri;
    final nombre = uri.toString().substring(raiz.toString().length);
    final referencias = dependencias[nombre] = {};
    for (final entrada in directiva.allMatches(archivo.readAsStringSync())) {
      final destino = entrada.group(1)!;
      if (destino.startsWith('package:alojario/')) {
        referencias.add(destino.substring('package:alojario/'.length));
      } else if (destino.contains(':')) {
        referencias.add(destino);
      } else {
        referencias.add(
          uri.resolve(destino).toString().substring(raiz.toString().length),
        );
      }
    }
  }

  test('Los imports y las exportaciones de lib no forman ciclos', () {
    final revisados = <String>{};
    final camino = <String>[];
    void visitar(String nombre) {
      if (camino.contains(nombre)) {
        fail([...camino.skip(camino.indexOf(nombre)), nombre].join(' → '));
      }
      if (!revisados.add(nombre)) return;
      camino.add(nombre);
      for (final destino in dependencias[nombre]!) {
        if (!destino.contains(':')) visitar(destino);
      }
      camino.removeLast();
    }

    expect(dependencias, contains('main.dart'));
    dependencias.keys.forEach(visitar);
  });

  test('Dominio, pantallas y repositorios respetan la separación de capas', () {
    for (final MapEntry(key: archivo, value: destinos)
        in dependencias.entries) {
      for (final destino in destinos) {
        final dominio = archivo.contains('/domain/');
        final vista = archivo.contains('/presentation/');
        final datos = archivo.contains('/data/');
        final sdk =
            destino.startsWith('package:supabase') ||
            destino.startsWith('package:shared_preferences');
        final mezcla =
            ((dominio || vista) && (destino.contains('/data/') || sdk)) ||
            ((dominio || datos) &&
                (destino.contains('/presentation/') ||
                    destino.startsWith('core/di/'))) ||
            (dominio && destino.startsWith('core/navigation/'));
        expect(mezcla, isFalse, reason: '$archivo → $destino');
      }
    }
  });
}
