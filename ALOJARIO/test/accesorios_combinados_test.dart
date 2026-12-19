import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/models/jugador_model.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';
import 'package:alojario/features/jugador/domain/usecases/comprar_accesorio.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';

void main() {
  test('Una mochila no reemplaza al sombrero, se guardan ambos', () async {
    final c = JugadorController(
      JugadorRepositoryImpl(JugadorMemoryDataSource()),
    );
    await c.seleccionar(nombre: 'Explorador', personaje: 'Goti');
    for (var i = 0; i < 4; i++) {
      expect(await c.otorgar(actividad: 'premio_$i', cantidad: 100), isTrue);
    }

    expect(await c.comprar('sombrero'), ResultadoCompra.comprado);
    expect(c.accesorioEquipado, 'sombrero');
    expect(await c.comprar('mochila'), ResultadoCompra.comprado);
    expect(c.accesorioEquipado, 'sombrero');
    expect(c.accesorioEspalda, 'mochila');
    expect(c.accesorios, containsAll(['sombrero', 'mochila']));
    expect(c.gotitas, 215);

    // Cambiar de gorro mantiene la mochila y no vuelve a cobrarla.
    expect(await c.comprar('gorro'), ResultadoCompra.comprado);
    expect(c.accesorioEquipado, 'gorro');
    expect(c.accesorioEspalda, 'mochila');
    expect(await c.equipar('sombrero'), isTrue);
    expect(c.accesorioEquipado, 'sombrero');
    expect(c.accesorioEspalda, 'mochila');
    expect(await c.comprar('mochila'), ResultadoCompra.yaComprado);

    final restaurado = JugadorModel.fromEntity(c.jugador!).toEntity();
    expect(restaurado.accesorioEquipado, 'sombrero');
    expect(restaurado.accesorioEspalda, 'mochila');
    c.dispose();
  });
}
