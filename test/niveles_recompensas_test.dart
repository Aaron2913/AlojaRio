import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/datasources/supabase_jugador_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';
import 'package:alojario/features/jugador/data/repositories/supabase_jugador_repository.dart';
import 'package:alojario/features/jugador/domain/entities/jugador.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/limpieza/presentation/state/limpieza_controller.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fixtures/perfil_supabase.dart';

void main() {
  test(
    'Un pago antiguo permite avanzar sin duplicar premios ni logros',
    () async {
      final c = JugadorController(
        JugadorRepositoryImpl(JugadorMemoryDataSource()),
      );
      addTearDown(c.dispose);
      await c.seleccionar(nombre: 'Mar', personaje: 'Tuga');
      for (final par in {
        'limpiar_rio': JuegoNivel.limpieza,
        'memoria_parejas': JuegoNivel.memoria,
        'clasifica_residuos': JuegoNivel.clasificacion,
        'mito_verdad': JuegoNivel.mito,
        'crucigrama': JuegoNivel.crucigrama,
        'sopa_letras': JuegoNivel.sopa,
      }.entries) {
        await c.otorgar(actividad: par.key, cantidad: 20);
        expect(c.premioDisponible(par.value, 1), 0);
        final nivel = await c.completarNivel(par.value, 1);
        expect(nivel.nueva, isTrue);
        expect(nivel.yaCobrada, isTrue);
        expect(nivel.premio, 0);
        expect(c.nivelActual(par.value), 2);
        expect(c.premioDisponible(par.value, 2), par.value.premio(2));
      }
      final perfil = c.jugador!;
      final historial = [
        ...perfil.retosCompletados,
        ...perfil.recompensasCobradas,
      ];
      expect(
        perfil.copyWith(retosCompletados: historial).actividadesCompletadas,
        6,
      );
      expect(c.gotitas, 120);
      expect(c.estrellas, 6);
    },
  );

  test(
    'La Tebaida exige los cuatro retos y entrega el premio final una sola vez',
    () async {
      final c = JugadorController(
        JugadorRepositoryImpl(JugadorMemoryDataSource()),
      );
      addTearDown(c.dispose);
      await c.seleccionar(nombre: 'Mar', personaje: 'Tuga');
      for (final reto in RetoSector.requisitos) {
        await expectLater(
          c.completarReto('mision_zona_sur', premio: 40),
          throwsStateError,
        );
        await c.completarSector(reto);
      }
      expect(c.gotitas, 90);
      expect((await c.completarSector(RetoSector.mision)).premio, 40);
      expect((await c.completarSector(RetoSector.mision)).yaCobrada, isTrue);
      expect(c.gotitas, 130);
    },
  );
  const objetivos = [6, 8, 12, 15, 18];
  for (var nivel = 1; nivel <= objetivos.length; nivel++) {
    test('Limpieza $nivel contiene exactamente los objetos necesarios', () {
      final c = LimpiezaController(
        disponibles: CatalogoJuego.demo.residuos,
        nivel: nivel,
      );
      addTearDown(c.dispose);
      expect(c.objetivo, objetivos[nivel - 1]);
      expect(c.tablero.map((r) => r.id).toSet(), hasLength(c.objetivo));
      for (final id in ['animal', 'flor', 'inexistente', 'juguete']) {
        expect(c.recoger(id), isFalse);
      }
      for (final residuo in c.tablero) {
        expect(c.terminado, isFalse);
        expect(c.recoger(residuo.id), isTrue);
        expect(c.recoger(residuo.id), isFalse);
      }
      expect(c.terminado, isTrue);
      c.reiniciar();
      expect(c.puntos, 0);
      expect(c.terminado, isFalse);
    });
  }

  test(
    'Los indicadores clásicos y los registros de la nube cuentan una vez',
    () {
      const j = Jugador(
        nombre: 'Sol',
        personaje: 'Goti',
        mejorPuntaje: 4,
        misionCompletada: true,
        retosCompletados: [
          'limpiar_rio',
          'trivia_agua',
          'limpia_rio_nivel_1',
          'limpia_rio_nivel_2',
        ],
      );
      expect(j.actividadesCompletadas, 3);
      expect(j.nivelGuardian, 2);
      expect(j.copyWith(retosCompletados: []).actividadesCompletadas, 2);
      expect(
        const Jugador(
          nombre: 'A',
          personaje: 'Coli',
          retosCompletados: ['limpiar_rio'],
        ).misionCompletada,
        isTrue,
      );
    },
  );

  test(
    'Cada juego valida la secuencia, los importes y las repeticiones',
    () async {
      final c = JugadorController(
        JugadorRepositoryImpl(JugadorMemoryDataSource()),
      );
      addTearDown(c.dispose);
      await c.seleccionar(nombre: 'Mar', personaje: 'Tuga');
      for (final juego in JuegoNivel.values) {
        final premios = switch (juego) {
          JuegoNivel.sopa => [15, 20, 25, 30, 35],
          JuegoNivel.sauces => [20, 25, 30, 35, 40],
          _ => [10, 15, 20, 25, 30],
        };
        await expectLater(c.completarNivel(juego, 2), throwsStateError);
        await expectLater(c.completarNivel(juego, 6), throwsRangeError);
        for (var n = 1; n <= 5; n++) {
          final saldo = c.gotitas;
          expect(c.nivelActual(juego), n);
          expect(c.premioDisponible(juego, n), premios[n - 1]);
          final puntaje = juego == JuegoNivel.trivia ? 2 : null;
          expect(
            (await c.completarNivel(juego, n, puntaje: puntaje)).premio,
            premios[n - 1],
          );
          final repetida = await c.completarNivel(juego, n, puntaje: puntaje);
          expect(repetida.premio, 0);
          expect(repetida.yaCobrada, isTrue);
          expect(c.premioDisponible(juego, n), 0);
          expect(c.gotitas, saldo + premios[n - 1]);
        }
      }
      expect(c.estrellas, 40);
      expect(c.jugador!.actividadesCompletadas, 40);
    },
  );

  test(
    'Inicio y catálogo comparten avance, premio y medalla después de recargar',
    () async {
      SharedPreferences.setMockInitialValues({});
      Future<JugadorController> cargar() async {
        final datos = JugadorMemoryDataSource();
        await datos.cargar();
        final control = JugadorController(JugadorRepositoryImpl(datos));
        addTearDown(control.dispose);
        return control;
      }

      final primero = await cargar();
      await primero.seleccionar(nombre: 'Luz', personaje: 'Goti');
      await Future.wait([
        primero.completarMision(),
        primero.completarNivel(JuegoNivel.limpieza, 1),
      ]);
      final segundo = await cargar();
      expect(segundo.gotitas, 10);
      expect(segundo.estrellas, 1);
      expect(segundo.jugador!.misionCompletada, isTrue);
      expect(segundo.nivelActual(JuegoNivel.limpieza), 2);
      expect(await segundo.completarReto('limpiar_rio', premio: 30), isFalse);
      expect(segundo.gotitas, 10);
    },
  );

  test(
    'La confirmación de la nube distingue cero, error y pago real',
    () async {
      final datos = _Nube();
      final c = JugadorController(SupabaseJugadorRepository(datos));
      addTearDown(c.dispose);
      final sinPago = await c.completarNivel(JuegoNivel.sauces, 1);
      expect(sinPago.nueva, isTrue);
      expect(sinPago.premio, 0);
      expect(sinPago.yaCobrada, isFalse);
      datos.respuesta = {};
      await expectLater(c.completarMision(), throwsFormatException);
      expect(c.ocupado, isFalse);
      expect(c.jugador!.misionCompletada, isFalse);
      datos.respuesta = {
        'newly_completed': true,
        'awarded': true,
        'reward': 12,
      };
      final pago = await c.completarNivel(JuegoNivel.limpieza, 1);
      expect(pago.premio, 12);
      expect(c.jugador!.misionCompletada, isTrue);
      datos.respuesta = {
        'newly_completed': false,
        'awarded': false,
        'reward': 0,
      };
      final repetida = await c.completarNivel(JuegoNivel.limpieza, 1);
      expect(repetida.yaCobrada, isTrue);
      expect(repetida.premio, 0);
    },
  );

  test(
    'La trivia envía los aciertos a la RPC antes de acreditar el nivel',
    () async {
      final datos = _Nube();
      final c = JugadorController(SupabaseJugadorRepository(datos));
      addTearDown(c.dispose);
      await expectLater(
        c.completarNivel(JuegoNivel.trivia, 1),
        throwsArgumentError,
      );
      await expectLater(
        c.completarNivel(JuegoNivel.trivia, 1, puntaje: 1),
        throwsArgumentError,
      );
      await expectLater(
        c.completarNivel(JuegoNivel.limpieza, 1, puntaje: 3),
        throwsArgumentError,
      );
      expect(datos.registros, isEmpty);
      await c.completarNivel(JuegoNivel.trivia, 1, puntaje: 3);
      expect(datos.ultimoPuntaje, 3);
      expect(datos.registros.single['activity_id'], 'trivia_nivel_1');
    },
  );
}

// Simula la RPC y las lecturas posteriores sin usar claves ni red.
class _Nube implements SupabaseJugadorDataSource {
  Map<String, dynamic> respuesta = {
    'newly_completed': true,
    'awarded': false,
    'reward': 0,
  };
  final registros = <Map<String, dynamic>>[];
  int? ultimoPuntaje;
  @override
  Future<Map<String, dynamic>> completarActividad(
    String id, {
    int? puntaje,
  }) async {
    ultimoPuntaje = puntaje;
    if (respuesta['newly_completed'] == true) {
      registros.add({
        'activity_id': id,
        'reward_amount': respuesta['reward'],
        'best_score': puntaje,
      });
    }
    return respuesta;
  }

  @override
  Future<Map<String, dynamic>?> perfil() async => {
    ...perfilDePrueba(),
    'activities': registros,
  };
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
