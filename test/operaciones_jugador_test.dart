import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/jugador/data/datasources/supabase_jugador_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/supabase_jugador_repository.dart';
import 'package:alojario/features/jugador/presentation/pages/perfil_jugador.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/premios/presentation/pages/tienda_gotitas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fixtures/catalogo.dart';
import 'fixtures/perfil_supabase.dart';

class _Servidor implements SupabaseJugadorDataSource {
  final datos = perfilDePrueba(saldo: 90);
  bool acepta = true;
  @override
  Future<void> iniciarSesion() async {}
  @override
  Future<Map<String, dynamic>> catalogo() async => catalogoDePrueba();
  @override
  Future<Map<String, dynamic>> perfil() async => datos;
  @override
  Future<bool> cambiarApodo(String anterior, String nombre) async => acepta;
  @override
  Future<void> registrar({
    required String nombre,
    required String personaje,
  }) async {}
  @override
  Future<void> actualizarMascota(String personaje) async {}
  @override
  Future<bool> equipar(String id) async => true;
  @override
  Future<bool> quitar(String id) async => true;
  @override
  Future<String> comprar(String id, int precio) async => 'comprado';
  @override
  Future<Map<String, dynamic>> completarActividad(
    String id, {
    int? puntaje,
  }) async => {
    'newly_completed': true,
    'reward': 10,
    'awarded': true,
    'balance': 100,
  };
  @override
  Future<Map<String, String>> partidasPendientes() async => {
    'reto_album': 'marca',
  };
  @override
  Future<bool> descartarPartida(String id, String marca) async => acepta;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<JugadorController> _local() async {
  SharedPreferences.setMockInitialValues({});
  await AppDependencies.inicializar();
  final c = AppDependencies.jugadorController;
  await c.seleccionar(nombre: 'Luz', personaje: 'Goti');
  return c;
}

Future<void> _abrir(WidgetTester t, Widget pagina) async {
  await t.binding.setSurfaceSize(const Size(390, 850));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(MaterialApp(home: pagina));
  await t.pumpAndSettle();
}

Future<void> _tocar(WidgetTester t, Finder f) async {
  if (f.evaluate().isEmpty) {
    await t.scrollUntilVisible(
      f,
      240,
      scrollable: find.byType(Scrollable).first,
    );
  }
  if (f.hitTestable().evaluate().isEmpty) await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'La respuesta de escritura no basta si el perfil no refleja el resultado',
    () async {
      final servidor = _Servidor();
      final c = JugadorController(SupabaseJugadorRepository(servidor));
      addTearDown(c.dispose);
      await c.recargar();
      final anterior = c.jugador;
      for (final operacion in <Future<dynamic> Function()>[
        () => c.seleccionar(nombre: 'Luz', personaje: 'Tuga'),
        () => c.cambiarApodo('Luz'),
        () => c.cambiarMascota('Coli'),
        () => c.comprar('sombrero'),
        () => c.equipar('sombrero'),
        () => c.quitar('sombrero'),
        () => c.completarNivel(JuegoNivel.limpieza, 1),
      ]) {
        await expectLater(operacion(), throwsA(same(AppException.actualizar)));
        expect(c.jugador, same(anterior));
      }
      servidor.datos['display_name'] = 'Luz';
      await c.cambiarApodo('Luz');
      expect(c.jugador!.nombre, 'Luz');
      expect(c.errorSincronizacion, isNull);
    },
  );

  test(
    'Se conserva el perfil cuando otra sesión cambia el nombre o la partida',
    () async {
      final servidor = _Servidor()..acepta = false;
      final c = JugadorController(SupabaseJugadorRepository(servidor));
      addTearDown(c.dispose);
      await c.recargar();
      final lista = await c.partidasPendientes();
      expect(lista.single.titulo, 'Álbum natural');
      await expectLater(
        c.descartarPartida(lista.single),
        throwsA(same(AppException.cambioPendiente)),
      );
      await expectLater(
        c.cambiarApodo('Sol'),
        throwsA(same(AppException.cambioPendiente)),
      );
      expect(c.jugador!.nombre, 'Mar');
    },
  );

  test(
    'La lista omite logros y sopa resuelta. El descarte comprueba la versión',
    () async {
      final c = await _local();
      await c.guardarProgresoJuego('sopa_letras_nivel_1', {'completado': true});
      await c.guardarProgresoJuego('trivia_clasica', {
        'respuestas': [0],
      });
      await c.finalizarTrivia(4);
      await c.guardarPasoMapa('reto_album', 0);
      final inicial = (await c.partidasPendientes()).single;
      await c.guardarPasoMapa('reto_album', 1);
      await expectLater(
        c.descartarPartida(inicial),
        throwsA(same(AppException.cambioPendiente)),
      );
      expect(c.pasosMapa('reto_album'), [0, 1]);
      await c.descartarPartida((await c.partidasPendientes()).single);
      await AppDependencies.inicializar();
      final recargado = AppDependencies.jugadorController;
      expect(await recargado.partidasPendientes(), isEmpty);
      expect(recargado.pasosMapa('reto_album'), isEmpty);
      expect(recargado.jugador!.mejorPuntaje, 4);
      expect(recargado.gotitas, 30);
      expect(
        await recargado.cargarProgresoJuego('sopa_letras_nivel_1'),
        isNotNull,
      );
    },
  );

  testWidgets('Editar el apodo valida, guarda y mantiene la mascota elegida', (
    t,
  ) async {
    final c = await _local();
    await c.cambiarMascota('Coli');
    await _abrir(t, const PerfilJugadorPage());
    await _tocar(t, find.text('Editar apodo'));
    final campo = find.byKey(const Key('nuevo_apodo'));
    await t.enterText(campo, '  ');
    await t.pump();
    expect(find.textContaining('apodo válido'), findsOneWidget);
    expect(
      t
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Guardar'))
          .onPressed,
      isNull,
    );
    await t.enterText(campo, '  Río  ');
    await t.pumpAndSettle();
    await _tocar(t, find.text('Guardar'));
    expect(c.jugador!.nombre, 'Río');
    expect(find.text('Río'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await AppDependencies.inicializar();
    final perfil = AppDependencies.jugadorController.jugador!;
    expect(perfil.nombre, 'Río');
    expect(perfil.personaje, 'Coli');
  });

  testWidgets(
    'Cancelar conserva la partida y confirmar solo borra la seleccionada',
    (t) async {
      final c = await _local();
      await c.guardarProgresoJuego('trivia_clasica', {
        'nivel': 1,
        'version': 1,
        'respuestas': [2],
      });
      await c.guardarPasoMapa('historia_jipiro', 0);
      await _abrir(t, const PerfilJugadorPage());
      await _tocar(t, find.text('Partidas pendientes'));
      final borrar = find.byKey(const Key('descartar_trivia_clasica'));
      await _tocar(t, borrar);
      await _tocar(t, find.text('Cancelar'));
      expect(await c.cargarProgresoJuego('trivia_clasica'), isNotNull);
      await _tocar(t, borrar);
      await _tocar(t, find.text('Borrar avance'));
      expect(borrar, findsNothing);
      expect(find.text('Historia de Parque Jipiro'), findsOneWidget);
      await t.pumpWidget(const SizedBox.shrink());
      await AppDependencies.inicializar();
      final recargado = AppDependencies.jugadorController;
      expect(await recargado.cargarProgresoJuego('trivia_clasica'), isNull);
      expect(recargado.pasosMapa('historia_jipiro'), [0]);
    },
  );

  testWidgets('La tienda permite quitar y volver a equipar sin otro cobro', (
    t,
  ) async {
    final c = await _local();
    await c.otorgar(actividad: 'prueba', cantidad: 200);
    await c.comprar('sombrero');
    await c.comprar('mochila');
    await _abrir(t, const TiendaGotitasPage());
    final sombrero = find.byKey(const Key('icono_tienda_sombrero'));
    await _tocar(t, sombrero);
    expect(c.accesorioEquipado, isNull);
    expect(c.accesorioEspalda, 'mochila');
    expect(c.accesorios, contains('sombrero'));
    await _tocar(t, sombrero);
    expect(c.accesorioEquipado, 'sombrero');
    await _tocar(t, find.byKey(const Key('icono_tienda_mochila')));
    await t.pumpWidget(const SizedBox.shrink());
    await AppDependencies.inicializar();
    final recargado = AppDependencies.jugadorController;
    expect(recargado.accesorioEspalda, isNull);
    expect(recargado.accesorioEquipado, 'sombrero');
    expect(recargado.gotitas, 15);
    expect(recargado.accesorios, hasLength(2));
  });
}
