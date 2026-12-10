import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';

void main() {
  test('Cada juego otorga gotitas solo una vez por actividad', () async {
    final repo = JugadorRepositoryImpl(JugadorMemoryDataSource());
    final controlador = JugadorController(repo);
    await controlador.seleccionar(nombre: 'Ana', personaje: 'Tuga');
    expect(controlador.gotitas, 0);

    expect(await controlador.completarMision(), isTrue);
    expect(controlador.gotitas, 30);
    expect(await controlador.completarMision(), isFalse);
    expect(controlador.gotitas, 30);

    expect(await controlador.registrarTrivia(4), isTrue);
    expect(controlador.gotitas, 60);
    expect(await controlador.registrarTrivia(2), isFalse);
    expect(controlador.gotitas, 60);
    expect(controlador.jugador!.mejorPuntaje, 4);
    expect(controlador.jugador!.ultimoPuntaje, 2);
    controlador.dispose();
  });
}
