import 'dart:async';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/core/network/sesion_juego.dart';
import 'package:alojario/features/jugador/data/datasources/supabase_jugador_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/supabase_jugador_repository.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/onboarding/presentation/pages/acceso_juego.dart';
import 'package:alojario/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'fixtures/catalogo.dart';
import 'fixtures/perfil_supabase.dart';

Session _sesion(String id, {bool vencida = false}) =>
    Session(
        accessToken: 'prueba_sin_red',
        tokenType: 'bearer',
        user: User(
          id: id,
          appMetadata: const {},
          userMetadata: null,
          aud: 'authenticated',
          createdAt: '2026-01-01',
          isAnonymous: true,
        ),
      )
      ..expiresAt =
          DateTime.now().millisecondsSinceEpoch ~/ 1000 + (vencida ? -1 : 3600);

class _Auth implements GoTrueClient {
  SignOutScope? alcance;
  final eventos = StreamController<AuthState>.broadcast(sync: true);
  int altas = 0, renovaciones = 0, cierres = 0;
  bool falloRenovacion = false, falloCierre = false;
  @override
  Session? currentSession;
  @override
  Stream<AuthState> get onAuthStateChange => eventos.stream;
  @override
  Future<AuthResponse> signInAnonymously({
    Map<String, dynamic>? data,
    String? captchaToken,
  }) async {
    altas++;
    currentSession = _sesion('invitado');
    eventos.add(AuthState(AuthChangeEvent.signedIn, currentSession));
    return AuthResponse(session: currentSession);
  }

  @override
  Future<AuthResponse> refreshSession([String? refreshToken]) async {
    renovaciones++;
    await Future<void>.delayed(Duration.zero);
    if (falloRenovacion) throw const AuthException('detalle privado');
    currentSession = _sesion(currentSession!.user.id);
    eventos.add(AuthState(AuthChangeEvent.tokenRefreshed, currentSession));
    return AuthResponse(session: currentSession);
  }

  @override
  Future<void> signOut({SignOutScope scope = SignOutScope.local}) async {
    alcance = scope;
    cierres++;
    currentSession = null;
    eventos.add(const AuthState(AuthChangeEvent.signedOut, null));
    if (falloCierre) throw Exception('error de red');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Revocado implements SupabaseClient {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #rpc) {
      throw const PostgrestException(message: 'revocada', code: 'PT401');
    }
    return super.noSuchMethod(invocation);
  }
}

class _Lenta implements SupabaseJugadorDataSource {
  final peticion = Completer<void>();
  int escrituras = 0;
  @override
  Future<void> iniciarSesion() async {}
  @override
  Future<Map<String, dynamic>> catalogo() async => catalogoDePrueba();
  @override
  Future<Map<String, dynamic>> perfil() async => perfilDePrueba();
  @override
  Future<void> actualizarMascota(String personaje) async {
    escrituras++;
    await peticion.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Auth auth;
  late SesionJuego acceso;
  late int bloqueos;
  setUp(() {
    bloqueos = 0;
    auth = _Auth();
    acceso = SesionJuego(() => bloqueos++)..observar(auth);
  });
  tearDown(() async {
    acceso.dispose();
    await auth.eventos.close();
  });

  test(
    'Storage usa la sesión, descarga privada y descarta una respuesta tras salir',
    () async {
      auth.currentSession = _sesion('a');
      await acceso.preparar();
      final bytes = File(
        'assets/imagenes/barrios/jipiro.jpg',
      ).readAsBytesSync();
      final ruta = 'jipiro-${sha256.convert(bytes)}.jpg';
      final datos = catalogoDePrueba();
      (datos['content']['barrios'] as List).singleWhere(
        (b) => b['id'] == 'jipiro',
      )['foto'] = ruta;
      final barrio = CatalogoJuego.desdeServidor(
        datos,
      ).barrios.singleWhere((b) => b.id == 'jipiro');
      var llamadas = 0;
      final cliente = SupabaseClient(
        'https://prueba.invalid',
        'prueba',
        accessToken: () async => auth.currentSession!.accessToken,
        httpClient: MockClient((req) async {
          expect(req.method, 'GET');
          expect(req.url.path, '/storage/v1/object/alojario-barrios/$ruta');
          expect(req.headers['Authorization'], 'Bearer prueba_sin_red');
          if (++llamadas == 2) return http.Response('{}', 404);
          if (llamadas == 3) acceso.bloquear();
          if (llamadas == 4) return http.Response('{}', 401);
          return http.Response.bytes(bytes, 200);
        }),
      );
      addTearDown(cliente.dispose);
      final fuente = SupabaseJugadorDataSource(cliente, acceso);
      expect(await fuente.descargarFoto(barrio), bytes);
      await expectLater(
        fuente.descargarFoto(barrio),
        throwsA(isA<StorageException>()),
      );
      expect(acceso.value, EstadoAcceso.abierto);
      await expectLater(
        fuente.descargarFoto(barrio),
        throwsA(same(AppException.sesion)),
      );
      await acceso.entrar();
      final nueva = SupabaseJugadorDataSource(cliente, acceso);
      await expectLater(
        nueva.descargarFoto(barrio),
        throwsA(same(AppException.sesion)),
      );
      expect(acceso.value, EstadoAcceso.interrumpido);
      expect(llamadas, 4);
    },
  );

  test(
    'Sin credenciales solo una decisión explícita crea al invitado',
    () async {
      await expectLater(acceso.preparar(), throwsA(same(AppException.sesion)));
      expect(acceso.value, EstadoAcceso.sinCuenta);
      expect(auth.altas, 0);
      await Future.wait([acceso.entrar(), acceso.entrar()]);
      expect(auth.altas, 1);
      expect(acceso.usuario(acceso.generacion), 'invitado');
      await acceso.salir();
      expect(acceso.value, EstadoAcceso.cerrado);
      expect(auth.altas, 1);
      expect(auth.cierres, 1);
    },
  );

  test(
    'La sesión restaurada y renovada conserva la identidad sin crear otra cuenta',
    () async {
      auth.currentSession = _sesion('a', vencida: true);
      await Future.wait([acceso.preparar(), acceso.preparar()]);
      expect(auth.renovaciones, 1);
      expect(auth.altas, 0);
      expect(acceso.usuario(acceso.generacion), 'a');
      auth.eventos.addError(Exception('red intermitente'), StackTrace.current);
      expect(bloqueos, 0);
      auth.currentSession = _sesion('a', vencida: true);
      auth.falloRenovacion = true;
      await expectLater(
        acceso.asegurar(acceso.generacion),
        throwsA(same(AppException.sesion)),
      );
      expect(acceso.value, EstadoAcceso.interrumpido);
      auth.falloRenovacion = false;
      await acceso.entrar();
      expect(acceso.usuario(acceso.generacion), 'a');
      expect(auth.altas, 0);
    },
  );

  test(
    'Una respuesta de sesión revocada de PostgreSQL bloquea el acceso',
    () async {
      auth.currentSession = _sesion('a');
      await acceso.preparar();
      final fuente = SupabaseJugadorDataSource(_Revocado(), acceso);
      await expectLater(fuente.perfil(), throwsA(same(AppException.sesion)));
      expect(acceso.value, EstadoAcceso.interrumpido);
      expect(bloqueos, 1);
    },
  );

  test(
    'Una cuenta distinta no puede reutilizar el origen de la anterior',
    () async {
      auth.currentSession = _sesion('a');
      await acceso.preparar();
      final anterior = SupabaseJugadorDataSource(_Revocado(), acceso);
      auth.currentSession = _sesion('b');
      auth.eventos.add(
        AuthState(
          AuthChangeEvent.signedIn,
          auth.currentSession,
          fromBroadcast: true,
        ),
      );
      expect(acceso.value, EstadoAcceso.interrumpido);
      await acceso.entrar();
      expect(acceso.usuario(acceso.generacion), 'b');
      await expectLater(
        anterior.iniciarSesion(),
        throwsA(same(AppException.sesion)),
      );
      expect(bloqueos, 1);
    },
  );

  test(
    'Reanudar con sesión caducada oculta los datos y un cierre fallido no anuncia éxito',
    () async {
      auth.currentSession = _sesion('a');
      await acceso.preparar();
      auth.currentSession = _sesion('a', vencida: true);
      auth.falloRenovacion = true;
      acceso.didChangeAppLifecycleState(AppLifecycleState.resumed);
      expect(acceso.value, EstadoAcceso.entrando);
      await Future<void>.delayed(Duration.zero);
      expect(acceso.value, EstadoAcceso.interrumpido);
      auth.falloCierre = true;
      await acceso.salir();
      expect(acceso.value, EstadoAcceso.sinConfirmar);
      expect(auth.altas, 0);
    },
  );

  test(
    'Cerrar el controlador invalida la respuesta tardía y cancela la acción en cola',
    () async {
      final lenta = _Lenta();
      final control = JugadorController(SupabaseJugadorRepository(lenta));
      await control.recargar();
      expect(control.jugador!.nombre, 'Mar');
      final primera = expectLater(
        control.cambiarMascota('Tuga'),
        throwsA(isA<AppException>()),
      );
      final segunda = expectLater(
        control.cambiarMascota('Coli'),
        throwsA(same(AppException.sesion)),
      );
      control.dispose();
      lenta.peticion.complete();
      await Future.wait([primera, segunda]);
      expect(control.jugador, isNull);
      expect(lenta.escrituras, 1);
    },
  );

  testWidgets(
    'El primer inicio espera permiso y el cierre confirmado no crea otra cuenta',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      await t.pumpWidget(
        AlojarioApp(
          sesion: acceso,
          inicializar: () async {
            await Future<void>.value();
            await acceso.preparar();
            await AppDependencies.inicializar();
          },
        ),
      );
      await t.pumpAndSettle();
      expect(auth.altas, 0);
      await t.tap(find.text('Jugar como invitado'));
      await t.pump();
      await t.pump(const Duration(seconds: 3));
      await t.pump(const Duration(seconds: 1));
      final bienvenida = find.text('¡COMENZAR AVENTURA!');
      expect(bienvenida, findsOneWidget);
      final salida = confirmarSalida(t.element(find.byType(Scaffold)), acceso);
      await t.pumpAndSettle();
      await t.tap(find.text('Cerrar sesión'));
      await t.pumpAndSettle();
      await salida;
      await t.pumpAndSettle();
      expect(auth.alcance, SignOutScope.local);
      expect(acceso.value, EstadoAcceso.cerrado);
      expect(find.text('Sesión cerrada'), findsOneWidget);
      expect(auth.altas, 1);
      expect(auth.cierres, 1);
      expect(bienvenida, findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'La pérdida de sesión descarta el historial de navegación y los diálogos',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      auth.currentSession = _sesion('a');
      await t.pumpWidget(
        AlojarioApp(
          sesion: acceso,
          inicializar: () async {
            await acceso.preparar();
            await AppDependencies.inicializar();
          },
        ),
      );
      await t.pump();
      await t.pump(const Duration(seconds: 3));
      await t.pump(const Duration(seconds: 1));
      final nav = t.state<NavigatorState>(find.byType(Navigator));
      nav.push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('Datos privados')),
        ),
      );
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      confirmarSalida(t.element(find.text('Datos privados')), acceso);
      await t.pumpAndSettle();
      await t.tap(find.text('Cancelar'));
      await t.pumpAndSettle();
      expect(auth.cierres, 0);
      expect(find.text('Datos privados'), findsOneWidget);
      confirmarSalida(t.element(find.text('Datos privados')), acceso);
      await t.pumpAndSettle();
      auth.currentSession = null;
      auth.eventos.add(
        const AuthState(AuthChangeEvent.signedOut, null, fromBroadcast: true),
      );
      await t.pumpAndSettle();
      expect(find.text('Datos privados', skipOffstage: false), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Jugar como invitado'), findsOneWidget);
      expect(t.state<NavigatorState>(find.byType(Navigator)).canPop(), isFalse);
      expect(auth.altas, 0);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );
}
