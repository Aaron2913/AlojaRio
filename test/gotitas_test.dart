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

    // La misión de Inicio es el primer nivel, sin un pago clásico adicional.
    expect(await controlador.completarMision(), isTrue);
    expect(controlador.jugador!.misionCompletada, isTrue);
    expect(controlador.jugador!.retosCompletados, ['limpia_rio_nivel_1']);
    expect(controlador.gotitas, 10);
    expect(await controlador.completarMision(), isFalse);
    expect(controlador.gotitas, 10);

    expect(await controlador.registrarTrivia(4), isTrue);
    expect(controlador.gotitas, 40);
    expect(await controlador.registrarTrivia(2), isFalse);
    expect(controlador.gotitas, 40);
    expect(controlador.jugador!.mejorPuntaje, 4);
    expect(controlador.jugador!.ultimoPuntaje, 2);
    controlador.dispose();
  });
}
