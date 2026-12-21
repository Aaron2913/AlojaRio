import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/explorar/domain/usecases/buscar_barrios.dart';
import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:alojario/features/catalogo/data/contenido_demo.dart';
import 'package:alojario/features/jugador/data/datasources/supabase_jugador_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/supabase_jugador_repository.dart';
import 'package:alojario/features/jugador/domain/entities/liga.dart';
import 'package:alojario/features/jugador/domain/usecases/comprar_accesorio.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/premios/presentation/pages/liga_cristalino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fixtures/catalogo.dart';
import 'fixtures/perfil_supabase.dart';

void main() {
  test(
    'Edición inicial publicada y copia educativa de desarrollo coinciden',
    () {
      final datos = catalogoDePrueba();
      expect(datos['content'], leerEdicionDemo());
      final catalogo = CatalogoJuego.desdeServidor(datos);
      expect(catalogo.barrios, hasLength(13));
      expect(catalogo.trivia.map((n) => n.length), [5, 6, 7, 8, 10]);
      expect(catalogo.sopa.expand((n) => n.objetivos), hasLength(23));
      expect(catalogo.crucigramas.expand((n) => n), hasLength(26));
      expect(catalogo.sauces, hasLength(5));
    },
  );

  test(
    'Las respuestas vacías o inválidas no activan la demostración',
    () async {
      final nube = _Servidor();
      final c = JugadorController(SupabaseJugadorRepository(nube));
      addTearDown(c.dispose);
      nube.datos['content'] = null;
      await expectLater(c.recargar(), throwsA(same(AppException.sinContenido)));
      expect(() => c.catalogo, throwsA(same(AppException.catalogo)));
      nube.datos = catalogoDePrueba();
      nube.datos['content']['trivia'][0][0][2] = 90;
      await expectLater(c.recargar(), throwsA(same(AppException.catalogo)));
      nube.datos = catalogoDePrueba();
      nube.datos['rewards'].remove('limpia_rio_nivel_1');
      await expectLater(c.recargar(), throwsA(same(AppException.catalogo)));
      nube.datos = catalogoDePrueba();
      nube.datos['accessories'] = [];
      nube.datos['content']['barrios'] = [];
      await c.recargar();
      expect(c.catalogo.accesorios, isEmpty);
      expect(c.catalogo.barrios, isEmpty);
      expect(c.conectadoANube, isTrue);
      expect(c.errorSincronizacion, isNull);
    },
  );

  test(
    'El catálogo remoto gobierna recompensas, preguntas y precio confirmado',
    () async {
      final nube = _Servidor();
      nube.datos['today'] = {
        'day': '2026-12-19',
        'challenge': 'Reto de prueba',
        'weather': {
          'source': 'Prueba local',
          'time': '09:00',
          'temperature': 18.5,
        },
      };
      nube.datos['content']['clasica'][0][0] = 'Pregunta de prueba';
      nube.datos['rewards']['limpia_rio_nivel_1'] = 17;
      nube.datos['accessories'][0]['price'] = 45;
      final c = JugadorController(SupabaseJugadorRepository(nube));
      addTearDown(c.dispose);
      await c.recargar();
      expect(c.catalogo.clasica.first.texto, 'Pregunta de prueba');
      expect(c.catalogo.hoy!.clima, '18.5 °C · 09:00 · Prueba local');
      expect(c.catalogo.hoy!.reto, 'Reto de prueba');
      expect(c.premioDisponible(JuegoNivel.limpieza, 1), 17);
      expect(c.catalogo.accesorios.single.precio, 45);
      nube.datos['accessories'][0]['price'] = 53;
      expect(
        await c.comprar('sombrero', precio: 45),
        ResultadoCompra.precioCambiado,
      );
      expect(nube.precioConfirmado, 45);
      expect(c.gotitas, 90);
      expect(c.catalogo.accesorios.single.precio, 53);
      expect(c.accesorios, isEmpty);
    },
  );

  test(
    'Una publicación cambia los resultados en la misma sesión al recargar',
    () async {
      final nube = _Servidor();
      final c = JugadorController(SupabaseJugadorRepository(nube));
      addTearDown(c.dispose);
      await c.recargar();
      List<String> coincidencias() =>
          BuscarBarrios(c.catalogo.barrios, c.jugador)
              .buscar('del bosque', const FiltrosBarrios(zona: 1))
              .map((b) => b.id)
              .toList();
      expect(coincidencias(), isEmpty);
      nube.datos['revision'] = 2;
      nube.datos['content']['barrios'][0]['nombre'] = 'Sector del Bosque';
      await c.recargar();
      expect(coincidencias(), ['capuli_ii']);
      expect(c.catalogo.revision, 2);
      expect(c.gotitas, 90);
    },
  );

  test('No se publica un puesto contradictorio ni un podio repetido', () {
    for (final respuesta in [
      {
        'points': 4,
        'rank': 1,
        'podium': [20, 4],
      },
      {
        'points': 4,
        'rank': 2,
        'podium': [20, 4, 4],
      },
      {
        'points': 0,
        'rank': 1,
        'podium': [0],
      },
      {'points': 42, 'rank': null, 'podium': []},
    ]) {
      expect(
        () => Liga.desdeServidor(respuesta),
        throwsA(same(AppException.liga)),
      );
    }
    expect(
      Liga.desdeServidor({
        'points': 1,
        'rank': 4,
        'podium': [13, 10, 8],
      }).puesto,
      4,
    );
  });

  testWidgets(
    'La liga reintenta, muestra el estado vacío y actualiza el podio',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      await AppDependencies.inicializar();
      final nube = _Servidor();
      final control = JugadorController(SupabaseJugadorRepository(nube));
      addTearDown(control.dispose);
      await t.pumpWidget(
        MaterialApp(home: LigaCristalinoPage(control: control)),
      );
      await t.pumpAndSettle();
      expect(find.text('Reintentar'), findsOneWidget);
      expect(find.textContaining('interno'), findsNothing);
      nube.respuesta = {'points': 0, 'rank': null, 'podium': []};
      await t.tap(find.text('Reintentar'));
      await t.pumpAndSettle();
      expect(find.textContaining('Aún no hay puntajes'), findsOneWidget);
      nube.respuesta = {
        'points': 42,
        'rank': 2,
        'podium': [79, 42, 15],
      };
      await t.ensureVisible(find.text('Actualizar liga'));
      await t.tap(find.text('Actualizar liga'));
      await t.pumpAndSettle();
      expect(find.text('TU PUESTO · #2'), findsOneWidget);
      expect(find.text('79 ★'), findsOneWidget);
      expect(find.text('42 ★'), findsOneWidget);
      expect(find.text('Tú'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}

class _Servidor implements SupabaseJugadorDataSource {
  Map<String, dynamic> datos = catalogoDePrueba();
  Map<String, dynamic>? respuesta;
  int? precioConfirmado;

  @override
  Future<Map<String, dynamic>> catalogo() async => datos;
  @override
  Future<Map<String, dynamic>> liga() async =>
      respuesta ?? (throw Exception('interno'));
  @override
  Future<void> iniciarSesion() async {}
  @override
  Future<Map<String, dynamic>?> perfil() async => perfilDePrueba(saldo: 90);
  @override
  Future<String> comprar(String id, int precio) async {
    precioConfirmado = precio;
    return 'precio_cambiado';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
