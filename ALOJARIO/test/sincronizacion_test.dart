import 'package:alojario/core/config/configuracion_juego.dart';
import 'fixtures/catalogo.dart';
import 'dart:async';
import 'dart:convert';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/datasources/supabase_jugador_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';
import 'package:alojario/features/jugador/data/repositories/supabase_jugador_repository.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/jugador/domain/usecases/comprar_accesorio.dart';
import 'package:alojario/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'fixtures/perfil_supabase.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<JugadorController> local() async {
    final c = JugadorController(
      JugadorRepositoryImpl(JugadorMemoryDataSource()),
    );
    addTearDown(c.dispose);
    await c.recargar();
    return c;
  }

  test(
    'El perfil v3, los accesorios y la sopa sobreviven al cambio de apodo y al reinicio',
    () async {
      SharedPreferences.setMockInitialValues({
        JugadorMemoryDataSource.clave: jsonEncode({
          'nombre': 'Sol',
          'personaje': 'Tuga',
          'gotitas': 100,
          'puntosLiga': 120,
          'estrellas': 3,
          'retosCompletados': ['historia_jipiro'],
          'extraAnterior': true,
        }),
      });
      final c = await local();
      final palabras = ['AGUA'];
      final escritura = c.guardarProgresoJuego('sopa_letras_nivel_1', {
        'nivel': 1,
        'encontradas': palabras,
        'completado': false,
      });
      palabras.add('LOJA');
      await escritura;
      await c.comprar('sombrero');
      await c.seleccionar(nombre: '  Mar  ', personaje: 'Coli');
      final nuevo = await local();
      expect(nuevo.jugador!.nombre, 'Mar');
      expect(nuevo.jugador!.personaje, 'Coli');
      expect(nuevo.gotitas, 35);
      expect(nuevo.puntosLiga, 120);
      expect(nuevo.estrellas, 3);
      expect(nuevo.accesorioEquipado, 'sombrero');
      expect(nuevo.completo('historia_jipiro'), isTrue);
      final tablero = await nuevo.cargarProgresoJuego('sopa_letras_nivel_1');
      expect(tablero!['encontradas'], ['AGUA']);
      (tablero['encontradas'] as List).clear();
      expect(
        (await nuevo.cargarProgresoJuego(
          'sopa_letras_nivel_1',
        ))!['encontradas'],
        ['AGUA'],
      );
      final prefs = await SharedPreferences.getInstance();
      expect(
        jsonDecode(
          prefs.getString(JugadorMemoryDataSource.clave)!,
        )['extraAnterior'],
        isTrue,
      );
    },
  );

  test(
    'Los datos locales ilegibles se conservan sin iniciar un perfil vacío',
    () async {
      for (final texto in [
        '{mal',
        '{}',
        '{"nombre":"Mar","gotitas":"error"}',
      ]) {
        SharedPreferences.setMockInitialValues({
          JugadorMemoryDataSource.clave: texto,
        });
        await expectLater(local(), throwsA(same(AppException.lectura)));
        expect(
          (await SharedPreferences.getInstance()).getString(
            JugadorMemoryDataSource.clave,
          ),
          texto,
        );
      }
    },
  );

  test(
    'Comandos simultáneos se confirman en orden sin duplicar estrellas ni gastar de más',
    () async {
      final c = await local();
      await c.seleccionar(nombre: 'Sol', personaje: 'Coli');
      await c.otorgar(actividad: 'premio', cantidad: 80);
      final compras = await Future.wait([
        c.comprar('sombrero'),
        c.comprar('sombrero'),
        c.comprar('gorro'),
      ]);
      expect(compras, [
        ResultadoCompra.comprado,
        ResultadoCompra.yaComprado,
        ResultadoCompra.saldoInsuficiente,
      ]);
      await Future.wait([
        c.finalizarTrivia(5),
        c.finalizarTrivia(2),
        c.cambiarMascota('Goti'),
      ]);
      final copia = await local();
      expect(copia.gotitas, 45);
      expect(copia.estrellas, 2);
      expect(copia.jugador!.mejorPuntaje, 5);
      expect(copia.jugador!.ultimoPuntaje, 2);
      expect(copia.jugador!.personaje, 'Goti');
      expect(copia.accesorios, ['sombrero']);
      expect(c.ocupado, isFalse);
    },
  );

  test(
    'Una escritura rechazada no publica el saldo ni bloquea el siguiente intento',
    () async {
      final disco = _Disco();
      final c = JugadorController(
        JugadorRepositoryImpl(
          JugadorMemoryDataSource(abrir: () async => disco),
        ),
      );
      addTearDown(c.dispose);
      await c.recargar();
      await c.seleccionar(nombre: 'Sol', personaje: 'Goti');
      disco.disponible = false;
      await expectLater(
        c.finalizarTrivia(5),
        throwsA(same(AppException.escritura)),
      );
      expect(c.gotitas, 0);
      expect(c.jugador!.mejorPuntaje, -1);
      expect(c.ocupado, isFalse);
      disco.disponible = true;
      await c.finalizarTrivia(5);
      await c.recargar();
      expect(c.gotitas, 30);
      expect(c.jugador!.mejorPuntaje, 5);
      expect(c.estrellas, 1);
    },
  );

  test(
    'Los formularios rechazan apodos y personajes inválidos sin bloquear la cola',
    () async {
      final c = await local();
      for (final nombre in ['  ', 'x' * 25, 'a\nb', '🌊' * 25]) {
        await expectLater(
          c.seleccionar(nombre: nombre, personaje: 'Coli'),
          throwsArgumentError,
        );
      }
      await expectLater(
        c.seleccionar(nombre: 'Mar', personaje: 'otro'),
        throwsArgumentError,
      );
      expect(c.jugador, isNull);
      await c.seleccionar(nombre: 'Mar', personaje: 'Tuga');
      await expectLater(
        c.completarNivel(JuegoNivel.trivia, 1, puntaje: 6),
        throwsArgumentError,
      );
      expect(c.gotitas, 0);
      expect(c.ocupado, isFalse);
    },
  );

  test('La respuesta tardía no reemplaza una recarga más reciente', () async {
    final nube = _Nube();
    final c = JugadorController(
      SupabaseJugadorRepository(nube, limite: const Duration(milliseconds: 30)),
    );
    addTearDown(c.dispose);
    await c.recargar();
    final lenta = Completer<Map<String, dynamic>?>();
    nube.lectura = lenta.future;
    await expectLater(c.recargar(), throwsA(same(AppException.espera)));
    expect(c.gotitas, 10);
    expect(c.ocupado, isFalse);
    nube.lectura = null;
    nube.saldo = 42;
    await c.recargar();
    lenta.complete({'drop_balance': 1});
    await Future<void>.delayed(Duration.zero);
    expect(c.gotitas, 42);
    expect(c.errorSincronizacion, isNull);
  });

  test(
    'Tras una compra confirmada y lectura fallida se recupera el perfil sin repetir el cargo',
    () async {
      final nube = _Nube()..saldo = 90;
      final c = JugadorController(SupabaseJugadorRepository(nube));
      addTearDown(c.dispose);
      await c.recargar();
      nube.sinInventario = true;
      await expectLater(
        c.comprar('sombrero'),
        throwsA(same(AppException.actualizar)),
      );
      expect(c.errorSincronizacion, AppException.actualizar);
      expect(c.gotitas, 90);
      expect(c.accesorios, isEmpty);
      nube.sinInventario = false;
      await c.recargar();
      expect(c.errorSincronizacion, isNull);
      expect(c.gotitas, 25);
      expect(c.accesorios, ['sombrero']);
      expect(nube.compras, 1);
    },
  );

  test(
    'Una lectura incompleta conserva el perfil hasta el reintento',
    () async {
      final nube = _Nube();
      final c = JugadorController(SupabaseJugadorRepository(nube));
      addTearDown(c.dispose);
      await c.recargar();
      final confirmado = c.jugador;
      for (final datos in [
        perfilDePrueba()..remove('drop_balance'),
        perfilDePrueba()..remove('equipped_back'),
        perfilDePrueba()..['mascot'] = null,
        perfilDePrueba()..['league_points'] = 1.5,
        perfilDePrueba()..['stars'] = -1,
      ]) {
        nube.lectura = Future.value(datos);
        await expectLater(
          c.recargar(),
          throwsA(same(AppException.perfilInvalido)),
        );
        expect(c.jugador, same(confirmado));
        expect(c.errorSincronizacion, AppException.perfilInvalido);
      }
      nube.lectura = Future.value(perfilDePrueba(saldo: 0));
      nube.retos.add({'activity_id': 'reto_ayuda', 'best_score': null});
      await expectLater(
        c.recargar(),
        throwsA(same(AppException.perfilInvalido)),
      );
      expect(c.jugador, same(confirmado));
      nube.retos.single['reward_amount'] = 0;
      nube.objetos.add({'accessory_id': null});
      await expectLater(
        c.recargar(),
        throwsA(same(AppException.perfilInvalido)),
      );
      expect(c.jugador, same(confirmado));
      nube.objetos.clear();
      await c.recargar();
      expect(c.gotitas, 0);
      expect(c.completo('reto_ayuda'), isTrue);
      expect(c.jugador!.recompensasCobradas, isEmpty);
      expect(c.errorSincronizacion, isNull);
    },
  );

  test('Una sesión expirada no sustituye el perfil por DEMO', () async {
    final nube = _Nube();
    final c = JugadorController(SupabaseJugadorRepository(nube));
    addTearDown(c.dispose);
    await c.recargar();
    nube.expirada = true;
    await expectLater(c.recargar(), throwsA(same(AppException.sesion)));
    expect(c.conectadoANube, isTrue);
    expect(c.gotitas, 10);
    nube.expirada = false;
    await c.recargar();
    expect(c.errorSincronizacion, isNull);
  });

  test('Un modo ambiguo o una conexión incompleta no se abren como DEMO', () {
    String claveAnterior(String rol) {
      final datos = base64Url.encode(utf8.encode(jsonEncode({'role': rol})));
      return 'cabecera.${datos.replaceAll('=', '')}.firma';
    }

    const publica = 'sb_publishable_prueba';
    for (final (url, clave, demo) in [
      ('', '', false),
      ('https://ejemplo.test', '', true),
      ('https://ejemplo.test', publica, true),
      ('ejemplo', publica, false),
      ('https://nombre@ejemplo.test', publica, false),
      ('http://ejemplo.test', publica, false),
      ('https://ejemplo.test', 'sb_secret_prueba', false),
      ('https://ejemplo.test', ' sb_secret_prueba', false),
      ('https://ejemplo.test', 'sin.formato.valido', false),
      ('https://ejemplo.test', claveAnterior('service_role'), false),
      ('https://ejemplo.test', claveAnterior('authenticated'), false),
    ]) {
      expect(
        () => ConfiguracionJuego.validar(url: url, clave: clave, demo: demo),
        throwsA(same(AppException.configuracion)),
      );
    }
    ConfiguracionJuego.validar(url: '', clave: '', demo: true);
    ConfiguracionJuego.validar(
      url: 'https://ejemplo.test',
      clave: publica,
      demo: false,
    );
    ConfiguracionJuego.validar(
      url: 'http://127.0.0.1:54321',
      clave: claveAnterior('anon'),
      demo: false,
    );
  });

  testWidgets(
    'El splash espera, oculta los detalles de error y reintenta sin reiniciar',
    (tester) async {
      final espera = Completer<void>();
      var intentos = 0;
      await tester.pumpWidget(
        AlojarioApp(
          inicializar: () async {
            if (++intentos == 1) return espera.future;
            await AppDependencies.inicializar();
          },
        ),
      );
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('Preparando tu aventura…'), findsOneWidget);
      espera.completeError(Exception('detalle interno'));
      await tester.pump();
      expect(find.textContaining('detalle interno'), findsNothing);
      await tester.tap(find.text('Reintentar'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      expect(intentos, 2);
      expect(find.text('¡COMENZAR AVENTURA!'), findsOneWidget);
    },
  );
}

class _Nube implements SupabaseJugadorDataSource {
  int saldo = 10;
  int compras = 0;
  bool sinInventario = false;
  bool expirada = false;
  final retos = <Map<String, dynamic>>[];
  final objetos = <Map<String, dynamic>>[];
  Future<Map<String, dynamic>?>? lectura;
  @override
  Future<void> iniciarSesion() async {
    if (expirada) throw const AuthException('Sesión vencida');
  }

  @override
  Future<Map<String, dynamic>?> perfil() async {
    if (sinInventario) throw Exception('Sin red');
    final p = lectura == null ? perfilDePrueba(saldo: saldo) : await lectura!;
    if (p == null) return null;
    return {
      ...p,
      'activities': retos,
      'inventory': [
        ...objetos,
        if (compras > 0) {'accessory_id': 'sombrero', 'price_paid': 65},
      ],
    };
  }

  @override
  Future<Map<String, dynamic>> catalogo() async => catalogoDePrueba();
  @override
  Future<String> comprar(String id, int precio) async {
    compras++;
    saldo -= precio;
    return 'comprado';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Disco implements SharedPreferences {
  bool disponible = true;
  String? perfil;
  @override
  Future<void> reload() async {}
  @override
  String? getString(String key) => perfil;
  @override
  Future<bool> setString(String key, String value) async {
    if (disponible) perfil = value;
    return disponible;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
