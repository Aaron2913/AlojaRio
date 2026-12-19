import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/explorar/data/repositories/historia_zona_repository_local.dart';

void main() {
  const repo = HistoriaZonaRepositoryLocal();

  test('Las tres zonas tienen tres escenas y una pregunta', () {
    for (final id in [1, 2, 3]) {
      final zona = repo.obtener(id);
      expect(zona.escenas.length, 3);
      expect(zona.pregunta.isNotEmpty, true);
      expect(zona.explicacion.isNotEmpty, true);
    }
  });

  test('Las zonas tienen identidades independientes', () {
    expect(repo.obtener(1).nombre, 'Zona Sur');
    expect(repo.obtener(2).nombre, 'Zona Centro');
    expect(repo.obtener(3).nombre, 'Zona Norte');
  });
}
