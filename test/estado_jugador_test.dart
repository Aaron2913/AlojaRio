import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/explorar/presentation/pages/aventura_pages.dart';
import 'package:alojario/features/explorar/presentation/pages/historia_barrio_page.dart';
import 'package:alojario/features/jugador/data/datasources/supabase_jugador_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/supabase_jugador_repository.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';
import 'package:alojario/features/retos/presentation/pages/retos_sector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fixtures/catalogo.dart';
import 'fixtures/perfil_supabase.dart';

class _Nube implements SupabaseJugadorDataSource {
  final estado = perfilDePrueba()
    ..['activities'] = [
      {'activity_id': 'trivia_nivel_1', 'reward_amount': 10, 'best_score': 4},
    ]
    ..['inventory'] = [
      {'accessory_id': 'sombrero', 'price_paid': 41},
      {'accessory_id': 'gorro', 'price_paid': null},
    ]
    ..['exploration'] = <String, dynamic>{
      'reto_album': {
        'edicion': 1,
        'version': 1,
        'pasos': [1],
      },
    };
  List<int> confirmados = [];
  @override
  Future<void> iniciarSesion() async {}
  @override
  Future<Map<String, dynamic>> catalogo() async => catalogoDePrueba();
  @override
  Future<Map<String, dynamic>> perfil() async => estado;
  @override
  Future<List<int>> guardarPasoMapa(String id, int paso, int revision) async {
    expect((id, paso, revision), ('reto_album', 0, 1));
    return confirmados;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _iniciar([WidgetTester? tester]) async {
  if (tester != null) {
    await tester.binding.setSurfaceSize(const Size(430, 1100));
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }
  SharedPreferences.setMockInitialValues({});
  await AppDependencies.inicializar();
  await AppDependencies.jugadorController.seleccionar(
    nombre: 'Mar',
    personaje: 'Goti',
  );
}

Future<void> _pulsar(WidgetTester tester, String texto) async {
  final elemento = find.text(texto);
  await tester.ensureVisible(elemento);
  await tester.pumpAndSettle();
  await tester.tap(elemento);
  await tester.pumpAndSettle();
}

Future<void> _reabrir(WidgetTester tester, Widget pagina) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await AppDependencies.inicializar();
  await tester.pumpWidget(MaterialApp(home: pagina));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'La lectura remota conserva precios históricos y rechaza datos parciales',
    () async {
      final nube = _Nube();
      final c = JugadorController(SupabaseJugadorRepository(nube));
      addTearDown(c.dispose);
      await c.recargar();
      final anterior = c.jugador!;
      expect(anterior.recordsTrivia, {'trivia_nivel_1': 4});
      expect(anterior.accesorios, ['sombrero', 'gorro']);
      expect(anterior.preciosPagados, {'sombrero': 41});
      expect(anterior.actividadesCompletadas, 1);
      expect(c.pasosMapa('reto_album'), [1]);
      nube.estado['activities'][0]['best_score'] = 6;
      await expectLater(
        c.recargar(),
        throwsA(same(AppException.perfilInvalido)),
      );
      nube.estado.remove('inventory');
      await expectLater(
        c.recargar(),
        throwsA(same(AppException.perfilInvalido)),
      );
      expect(c.jugador, same(anterior));
    },
  );

  test('El servidor debe confirmar el paso nuevo y los anteriores', () async {
    final nube = _Nube();
    final c = JugadorController(SupabaseJugadorRepository(nube));
    addTearDown(c.dispose);
    await c.recargar();
    for (final parcial in [
      [1],
      [0],
      [0, 0, 1],
    ]) {
      nube.confirmados = parcial;
      await expectLater(
        c.guardarPasoMapa('reto_album', 0),
        throwsA(same(AppException.perfilInvalido)),
      );
      expect(c.pasosMapa('reto_album'), [1]);
    }
    nube.confirmados = [0, 1];
    await c.guardarPasoMapa('reto_album', 0);
    expect(c.pasosMapa('reto_album'), [0, 1]);
    expect(c.gotitas, 10);
  });

  test(
    'La demo conserva el mejor resultado y descuenta el precio una vez',
    () async {
      await _iniciar();
      final c = AppDependencies.jugadorController;
      for (final n in [3, 5, 2]) {
        await c.completarNivel(JuegoNivel.trivia, 1, puntaje: n);
      }
      expect(c.gotitas, 10);
      await c.otorgar(actividad: 'prueba', cantidad: 65);
      await c.comprar('sombrero');
      await c.comprar('sombrero');
      await AppDependencies.inicializar();
      final perfil = AppDependencies.jugadorController.jugador!;
      expect(perfil.gotitas, 10);
      expect(perfil.preciosPagados, {'sombrero': 65});
      expect(perfil.recordsTrivia, {'trivia_nivel_1': 5});
    },
  );

  testWidgets('La Tebaida recupera elementos y paga solo al finalizar', (
    tester,
  ) async {
    await _iniciar(tester);
    const pagina = DescubreElementosPage();
    await tester.pumpWidget(const MaterialApp(home: pagina));
    final elementos = AppDependencies.catalogo.descubre
        .map((e) => e.$1)
        .toList();
    await _pulsar(tester, elementos.first);
    await _reabrir(tester, pagina);
    expect(find.textContaining('¡1 DE 4!'), findsOneWidget);
    expect(AppDependencies.jugadorController.gotitas, 0);
    for (final elemento in elementos.skip(1)) {
      await _pulsar(tester, elemento);
    }
    await _reabrir(tester, pagina);
    final c = AppDependencies.jugadorController;
    expect(c.completo('reto_descubre'), isTrue);
    expect(c.pasosMapa('reto_descubre'), isEmpty);
    expect(c.gotitas, RetoSector.descubre.premio);
  });

  testWidgets(
    'Cerrar tras el último elemento permite recuperar un premio pendiente',
    (tester) async {
      await _iniciar(tester);
      final c = AppDependencies.jugadorController;
      for (int i = 0; i < c.catalogo.descubre.length; i++) {
        await c.guardarPasoMapa('reto_descubre', i);
      }
      expect(c.gotitas, 0);
      await _reabrir(tester, const DescubreElementosPage());
      await _reabrir(tester, const DescubreElementosPage());
      expect(
        AppDependencies.jugadorController.gotitas,
        RetoSector.descubre.premio,
      );
      expect(find.textContaining('¡0 DE 4!'), findsOneWidget);
    },
  );

  testWidgets('El viaje y la historia de Jipiro reanudan su propia escena', (
    tester,
  ) async {
    await _iniciar(tester);
    final c = AppDependencies.jugadorController;
    await expectLater(
      c.guardarPasoMapa('historia_jipiro', 1),
      throwsA(same(AppException.perfilInvalido)),
    );
    const viaje = ViajeAlPasadoPage();
    const historia = HistoriaBarrioPage(barrioId: 'jipiro');
    await tester.pumpWidget(const MaterialApp(home: viaje));
    await _pulsar(tester, 'SIGUIENTE ÉPOCA');
    await _reabrir(tester, historia);
    await _pulsar(tester, '¡SIGUIENTE DESCUBRIMIENTO!');
    await _reabrir(tester, viaje);
    expect(find.text('Los puentes de Loja'), findsOneWidget);
    await _reabrir(tester, historia);
    expect(find.text('HISTORIA 2/3'), findsOneWidget);
    expect(AppDependencies.jugadorController.gotitas, 0);
  });
}
