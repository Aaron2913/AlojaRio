import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Las compras sobreviven a una recarga del repositorio local', () async {
    SharedPreferences.setMockInitialValues({});
    final ds = JugadorMemoryDataSource();
    await ds.cargar();
    final controller = JugadorController(JugadorRepositoryImpl(ds));
    await controller.seleccionar(nombre: 'Lu', personaje: 'Goti');
    await controller.otorgar(actividad: 'm1', cantidad: 90);
    await controller.comprar('sombrero');
    await controller.completarReto('sopa_letras_nivel_1', premio: 15);
    await controller.cambiarMascota('Tuga');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final nuevo = JugadorMemoryDataSource();
    await nuevo.cargar();
    expect(nuevo.leer()?.toEntity().nombre, 'Lu');
    expect(nuevo.leer()?.toEntity().gotitas, 40);
    expect(nuevo.leer()?.toEntity().accesorios, contains('sombrero'));
    expect(nuevo.leer()?.toEntity().personaje, 'Tuga');
    expect(
      nuevo.leer()?.toEntity().retosCompletados,
      contains('sopa_letras_nivel_1'),
    );
    controller.dispose();
  });
}
