import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/jugador/domain/usecases/comprar_accesorio.dart';

void main() {
  test('La compra descuenta gotitas, equipa y no permite duplicados', () async {
    final c = JugadorController(
      JugadorRepositoryImpl(JugadorMemoryDataSource()),
    );
    await c.seleccionar(nombre: 'María', personaje: 'Coli');
    expect(await c.comprar('sombrero'), ResultadoCompra.saldoInsuficiente);
    expect(c.gotitas, 0);
    expect(await c.otorgar(actividad: 'mision_1', cantidad: 30), isTrue);
    expect(await c.otorgar(actividad: 'mision_2', cantidad: 40), isTrue);
    expect(c.gotitas, 70);
    expect(await c.comprar('sombrero'), ResultadoCompra.comprado);
    expect(c.gotitas, 5);
    expect(c.accesorios, contains('sombrero'));
    expect(c.accesorioEquipado, 'sombrero');
    expect(await c.comprar('sombrero'), ResultadoCompra.yaComprado);
    expect(c.gotitas, 5);
    expect(await c.comprar('mochila'), ResultadoCompra.saldoInsuficiente);
    expect(c.gotitas, 5);
    expect(c.puntosLiga, 70); // No se descuentan al comprar.
    c.dispose();
  });

  test('Las gotitas por misión sólo se abonan una vez', () async {
    final c = JugadorController(
      JugadorRepositoryImpl(JugadorMemoryDataSource()),
    );
    await c.seleccionar(nombre: 'Leo', personaje: 'Goti');
    expect(await c.completarReto('sopa_letras', premio: 20), isTrue);
    expect(await c.completarReto('sopa_letras', premio: 20), isFalse);
    expect(c.gotitas, 20);
    expect(c.jugador!.retosCompletados, contains('sopa_letras'));
    c.dispose();
  });
}
