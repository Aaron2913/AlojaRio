import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/features/sauces_norte/data/datasources/misiones_sauces_local_datasource.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/explorar/data/repositories/barrio_repository_local.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Sauces Norte contiene cinco niveles educativos independientes', () {
    final niveles = MisionesSaucesLocalDataSource.niveles;
    expect(niveles, hasLength(5));
    expect(niveles.map((n) => n.actividadId).toSet(), {
      'sauces_norte_nivel_1',
      'sauces_norte_nivel_2',
      'sauces_norte_nivel_3',
      'sauces_norte_nivel_4',
      'sauces_norte_nivel_5',
    });
    expect(niveles.every((n) => n.preguntas.length == 3), isTrue);
  });

  test(
    'los dos barrios Sauces existen y comparten los mismos IDs de misión',
    () {
      const repositorio = BarrioRepositoryLocal();
      expect(repositorio.obtener('sauces_i').zonaId, 3);
      expect(repositorio.obtener('sauces_ii').zonaId, 3);
      expect(
        MisionesSaucesLocalDataSource.niveles.first.actividadId,
        'sauces_norte_nivel_1',
      );
    },
  );

  test('el contenido distingue drenaje urbano y marca las simulaciones', () {
    final textos = MisionesSaucesLocalDataSource.niveles
        .expand((nivel) => nivel.preguntas)
        .map((pregunta) => pregunta.situacion)
        .join(' ');
    expect(textos, contains('desbordamiento'));
    expect(textos, contains('SIMULACIÓN EDUCATIVA'));
  });

  test(
    'cada nivel entrega recompensa una sola vez y conserva los anteriores',
    () async {
      SharedPreferences.setMockInitialValues({});
      final datasource = JugadorMemoryDataSource();
      await datasource.cargar();
      final controller = JugadorController(JugadorRepositoryImpl(datasource));
      await controller.seleccionar(nombre: 'Sol', personaje: 'Coli');

      expect(
        await controller.completarReto('sauces_norte_nivel_1', premio: 20),
        isTrue,
      );
      expect(
        await controller.completarReto('sauces_norte_nivel_1', premio: 20),
        isFalse,
      );
      expect(
        await controller.completarReto('sauces_norte_nivel_2', premio: 25),
        isTrue,
      );
      expect(controller.gotitas, 45);
      expect(controller.completo('sauces_norte_nivel_1'), isTrue);
      expect(controller.completo('sauces_norte_nivel_2'), isTrue);
    },
  );
}
