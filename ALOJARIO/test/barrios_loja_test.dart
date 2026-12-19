import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/explorar/data/repositories/barrio_repository_local.dart';

void main() {
  const repo = BarrioRepositoryLocal();
  test('13 barrios, cada uno con foto e historia propia', () {
    final todos = [
      for (final zona in [1, 2, 3]) ...repo.porZona(zona),
    ];
    expect(todos.length, 13);
    expect(todos.map((b) => b.id).toSet().length, 13);
    expect(repo.porZona(1).length, 4);
    expect(repo.porZona(2).length, 3);
    expect(repo.porZona(3).length, 6);
    for (final b in todos) {
      expect(b.escenas.length, 3);
      expect(b.foto.startsWith('assets/imagenes/barrios/'), isTrue);
      expect(b.paginaFuente, greaterThan(0));
      expect(b.pregunta, isNotEmpty);
      expect(b.juego, isNotEmpty);
    }
  });
}
