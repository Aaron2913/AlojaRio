import 'dart:async';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';
import 'package:alojario/features/jugador/data/datasources/supabase_jugador_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/supabase_jugador_repository.dart';
import 'package:alojario/features/jugador/presentation/pages/partidas_pendientes.dart';
import 'package:alojario/features/jugador/presentation/pages/perfil_jugador.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fixtures/catalogo.dart';
import 'fixtures/perfil_supabase.dart';

class _Nube implements SupabaseJugadorDataSource {
  Map<String, dynamic>? datos = perfilDePrueba();
  int revision = 1, lecturas = 0, borrados = 0;
  bool sinRed = false, falloLista = false, ilegible = false;
  Completer<void>? espera;
  final marcas = {'trivia_clasica': 'v1'};

  @override
  Future<void> iniciarSesion() async {}
  @override
  Future<Map<String, dynamic>> catalogo() async {
    lecturas++;
    if (sinRed) throw AppException.conexion;
    return catalogoDePrueba()..['revision'] = revision;
  }

  @override
  Future<Map<String, dynamic>?> perfil() async {
    await espera?.future;
    if (ilegible) throw const FormatException();
    return datos;
  }

  @override
  Future<void> registrar({
    required String nombre,
    required String personaje,
  }) async {
    datos = perfilDePrueba()
      ..['display_name'] = nombre
      ..['mascot'] = personaje;
  }

  @override
  Future<bool> cambiarApodo(String anterior, String nombre) async {
    if (datos!['display_name'] != anterior) return false;
    datos!['display_name'] = nombre;
    return true;
  }

  @override
  Future<Map<String, String>> partidasPendientes() async {
    if (falloLista) throw AppException.conexion;
    return Map.of(marcas);
  }

  @override
  Future<bool> descartarPartida(String id, String marca) async {
    borrados++;
    if (marcas[id] != marca) return false;
    marcas.remove(id);
    marcas['viaje_pasado'] = 'v2';
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late JugadorController control;
  late _Nube nube;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    nube = _Nube();
    control = JugadorController(SupabaseJugadorRepository(nube));
    addTearDown(control.dispose);
  });

  test(
    'El alta y la edición publican el perfil confirmado sin otra recarga',
    () async {
      nube.datos = null;
      await control.recargar();
      expect(control.jugador, isNull);
      await control.seleccionar(nombre: 'Luna', personaje: 'Tuga');
      expect(control.jugador!.nombre, 'Luna');
      expect(control.jugador!.personaje, 'Tuga');
      await control.cambiarApodo('Sol');
      expect(control.jugador!.nombre, 'Sol');
      expect(nube.lecturas, 1);
    },
  );

  test(
    'Comparte recargas contiguas y respeta una escritura intermedia',
    () async {
      await control.recargar();
      nube.espera = Completer<void>();
      final primera = control.recargar();
      expect(control.recargar(), same(primera));
      final cambio = control.cambiarApodo('Luna');
      final ultima = control.recargar();
      expect(ultima, isNot(same(primera)));
      expect(control.recargar(), same(ultima));
      nube.espera!.complete();
      await Future.wait([primera, cambio, ultima]);
      expect(nube.lecturas, 3);
      expect(control.jugador!.nombre, 'Luna');
      expect(control.ocupado, isFalse);
      expect(control.actualizando, isFalse);
    },
  );

  test(
    'El catálogo y el perfil conservan juntos su última versión válida',
    () async {
      await control.recargar();
      final anterior = control.catalogo;
      nube.revision = 2;
      nube.datos = perfilDePrueba(saldo: -1);
      await expectLater(control.recargar(), throwsA(isA<AppException>()));
      expect(control.catalogo, same(anterior));
      expect(control.gotitas, 10);
      expect(control.errorSincronizacion, isNotNull);
      nube.datos = perfilDePrueba(saldo: 42);
      await control.recargar();
      expect(control.catalogo.revision, 2);
      expect(control.gotitas, 42);
      expect(control.errorSincronizacion, isNull);
    },
  );

  test(
    'Una respuesta ilegible permite reintentar sin exponer datos parciales',
    () async {
      await control.recargar();
      nube.ilegible = true;
      nube.revision = 2;
      await expectLater(
        control.recargar(),
        throwsA(AppException.perfilInvalido),
      );
      expect(control.errorSincronizacion, AppException.perfilInvalido);
      expect(control.catalogo.revision, 1);
      nube.ilegible = false;
      await control.recargar();
      expect(control.catalogo.revision, 2);
      expect(control.errorSincronizacion, isNull);
    },
  );

  test(
    'Cerrar una sesión invalida la lectura activa y las que estaban en cola',
    () async {
      final anterior = JugadorController(SupabaseJugadorRepository(nube));
      nube.espera = Completer<void>();
      final lectura = anterior.recargar();
      final siguiente = anterior.partidasPendientes();
      await Future<void>.delayed(Duration.zero);
      anterior.dispose();
      nube.espera!.complete();
      await Future.wait([
        expectLater(lectura, throwsA(AppException.sesion)),
        expectLater(siguiente, throwsA(AppException.sesion)),
        expectLater(anterior.recargar(), throwsA(AppException.sesion)),
      ]);
      expect(anterior.jugador, isNull);
      expect(anterior.ocupado, isFalse);
    },
  );

  Future<void> abrir(WidgetTester t, Widget pagina) async {
    await AppDependencies.inicializar();
    await control.recargar();
    await t.pumpWidget(MaterialApp(home: pagina));
    await t.pump();
  }

  Future<void> avanzar(WidgetTester t) async {
    for (int i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 220));
    }
  }

  void reanudar(WidgetTester t) {
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  }

  Inicio inicio(int indice) => Inicio(
    nombre: 'Mar',
    personaje: 'Goti',
    control: control,
    pestanaInicial: indice,
  );

  testWidgets(
    'Mapa actualiza el saldo al volver y libera el observador al salir',
    (t) async {
      await abrir(t, inicio(1));
      expect(find.text('10'), findsOneWidget);
      nube.datos = perfilDePrueba(saldo: 42);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await avanzar(t);
      expect(nube.lecturas, 1);
      reanudar(t);
      reanudar(t);
      await avanzar(t);
      expect(find.text('42'), findsOneWidget);
      expect(nube.lecturas, 2);
      await t.pumpWidget(const SizedBox.shrink());
      reanudar(t);
      await avanzar(t);
      expect(nube.lecturas, 2);
    },
  );

  testWidgets(
    'La reanudación espera al cierre de la pantalla que cubre Juegos',
    (t) async {
      await abrir(t, inicio(2));
      final nav = t.state<NavigatorState>(find.byType(Navigator));
      unawaited(
        nav.push<void>(
          MaterialPageRoute(
            builder: (_) => const Scaffold(body: Text('Partida')),
          ),
        ),
      );
      await avanzar(t);
      nube.datos = perfilDePrueba(saldo: 63);
      reanudar(t);
      await avanzar(t);
      expect(nube.lecturas, 1);
      expect(find.text('Partida'), findsOneWidget);
      nav.pop();
      await avanzar(t);
      expect(nube.lecturas, 2);
      expect(find.text('63'), findsOneWidget);
    },
  );

  testWidgets('El gesto mantiene el saldo sin red y el botón recupera datos', (
    t,
  ) async {
    await abrir(t, inicio(2));
    nube.sinRed = true;
    await t.drag(find.byType(ListView).first, const Offset(0, 480));
    await avanzar(t);
    expect(find.text('Sin conexión'), findsOneWidget);
    expect(control.gotitas, 10);
    nube.sinRed = false;
    nube.datos = perfilDePrueba(saldo: 47);
    await t.tap(find.byTooltip('Actualizar datos'));
    await avanzar(t);
    expect(find.text('Sin conexión'), findsNothing);
    expect(find.text('47'), findsOneWidget);
    expect(nube.lecturas, 3);
  });

  testWidgets(
    'El perfil sigue al servidor y respeta un compañero aún sin confirmar',
    (t) async {
      await abrir(t, PerfilJugadorPage(control: control));
      nube.datos!['mascot'] = 'Coli';
      await control.recargar();
      await avanzar(t);
      expect(find.byKey(const ValueKey('Coli')), findsOneWidget);
      final tuga = find.byKey(const Key('mascota_Tuga'));
      await t.scrollUntilVisible(tuga, 160);
      await t.pumpAndSettle();
      await t.tap(tuga);
      await t.drag(find.byType(ListView), const Offset(0, 800));
      nube.datos!['mascot'] = 'Goti';
      await control.recargar();
      await avanzar(t);
      expect(control.jugador!.personaje, 'Goti');
      expect(find.byKey(const ValueKey('Tuga')), findsOneWidget);
    },
  );

  for (final fallo in [false, true]) {
    testWidgets(
      'Vuelve a leer las partidas después de borrar sin repetir el borrado (fallo de red $fallo)',
      (t) async {
        await abrir(t, PartidasPendientesPage(control: control));
        await t.pumpAndSettle();
        nube.datos = perfilDePrueba(saldo: 39);
        await t.tap(find.text('Actualizar lista'));
        await t.pumpAndSettle();
        expect(control.gotitas, 39);
        await t.tap(find.byKey(const Key('descartar_trivia_clasica')));
        await t.pumpAndSettle();
        nube.falloLista = fallo;
        await t.tap(find.text('Borrar avance'));
        await t.pumpAndSettle();
        if (fallo) {
          nube.falloLista = false;
          await t.tap(find.text('Volver a consultar'));
          await t.pumpAndSettle();
        }
        expect(find.byKey(const Key('descartar_trivia_clasica')), findsNothing);
        expect(find.byKey(const Key('descartar_viaje_pasado')), findsOneWidget);
        expect(nube.borrados, 1);
      },
    );
  }
}
