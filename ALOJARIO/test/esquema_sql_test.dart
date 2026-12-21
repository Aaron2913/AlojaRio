import 'dart:convert';
import 'dart:io';
import 'package:alojario/features/explorar/domain/usecases/buscar_barrios.dart';
import 'package:alojario/features/premios/domain/consultar_tienda.dart';

import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:alojario/features/jugador/data/models/perfil_supabase.dart';
import 'package:alojario/features/jugador/domain/entities/liga.dart';
import 'package:flutter_test/flutter_test.dart';
import 'fixtures/catalogo.dart';
import 'fixtures/perfil_supabase.dart';

void main() {
  test('Perfil respeta propiedad del equipo, puntajes y claves únicas', () {
    final fila = {
      'activity_id': 'historia_antigua',
      'reward_amount': 0,
      'best_score': null,
    };
    final item = {'accessory_id': 'sombrero', 'price_paid': null};
    final historico = perfilDePrueba()
      ..['activities'] = [fila]
      ..['inventory'] = [item]
      ..['equipped_accessory'] = 'sombrero';
    expect(leerPerfilSupabase(historico, null).retosCompletados, [
      'historia_antigua',
    ]);
    for (final cambio in <Map<String, dynamic>>[
      {'last_score': 3, 'best_score': 2},
      {'last_score': -1, 'best_score': 0},
      {'equipped_back': 'mochila'},
      {'equipped_accessory': 'gorro'},
      {'display_name': ' Luz '},
      {
        'activities': [fila, fila],
      },
      {
        'inventory': [item, item],
      },
      {
        'activities': [Map.of(fila)..remove('best_score')],
      },
      {
        'inventory': [Map.of(item)..remove('price_paid')],
      },
    ]) {
      expect(
        () => leerPerfilSupabase({...historico, ...cambio}, null),
        throwsA(same(AppException.perfilInvalido)),
      );
    }
  });

  test('El día de Loja debe existir y el clima respeta los límites SQL', () {
    final datos = catalogoDePrueba();
    final clima = <String, dynamic>{
      'temperature': 0,
      'source': 'Prueba',
      'time': '00:00',
    };
    final hoy = <String, dynamic>{
      'day': '2024-02-29',
      'challenge': null,
      'weather': clima,
    };
    datos['today'] = hoy;
    expect(CatalogoJuego.desdeServidor(datos).hoy!.fecha, '29/2/2024');
    for (final valor in ['2026-02-29', '2026-04-31', '2026-02-01T00:00Z']) {
      hoy['day'] = valor;
      expect(
        () => CatalogoJuego.desdeServidor(datos),
        throwsA(same(AppException.catalogo)),
      );
    }
    hoy['day'] = '2026-01-01';
    for (final cambio in [
      {'time': '24:00'},
      {'time': '12:60'},
      {'temperature': 60.1},
      {'temperature': -91},
    ]) {
      hoy['weather'] = {...clima, ...cambio};
      expect(
        () => CatalogoJuego.desdeServidor(datos),
        throwsA(same(AppException.catalogo)),
      );
    }
  });

  if (const bool.fromEnvironment('CONTRATO_POSTGRES')) {
    test(
      'Flutter interpreta la salida de las tres RPC de PostgreSQL local',
      () {
        final json =
            jsonDecode(File('build/contrato-postgres.json').readAsStringSync())
                as Map<String, dynamic>;
        final catalogo = CatalogoJuego.desdeServidor(json['catalogo']);
        final jugador = leerPerfilSupabase(json['perfil'], catalogo);
        final liga = Liga.desdeServidor(json['liga']);
        expect(catalogo.hoy!.clima, contains('Estación de prueba'));
        expect(catalogo.barrios, hasLength(13));
        expect(
          catalogo.barrios.singleWhere((b) => b.id == 'jipiro').foto,
          'jipiro-${'a' * 64}.jpg',
        );
        expect(catalogo.barrios.where((b) => b.foto == null), hasLength(12));
        final buscar = BuscarBarrios(catalogo.barrios, jugador);
        expect(
          buscar
              .buscar(
                'ZAMORA',
                const FiltrosBarrios(zona: 3, avance: AvanceHistoria.enCurso),
              )
              .single
              .id,
          'jipiro',
        );
        expect(
          consultarTienda(
            catalogo.accesorios,
            jugador,
            vista: VistaTienda.propios,
            orden: OrdenTienda.catalogo,
          ).single.id,
          'sombrero',
        );
        expect(
          consultarTienda(
            catalogo.accesorios,
            jugador,
            vista: VistaTienda.comprables,
            orden: OrdenTienda.catalogo,
          ),
          isEmpty,
        );
        expect(jugador.gotitas, 35);
        expect(jugador.puntosLiga, 100);
        expect(jugador.accesorioEquipado, 'sombrero');
        expect(jugador.preciosPagados, {'sombrero': 65});
        expect(jugador.recordsTrivia, {'trivia_nivel_1': 4});
        expect(jugador.pasosMapa, {
          'historia_jipiro': [0],
        });
        expect(liga.puntos, jugador.puntosLiga);
        expect(liga.puesto, 2);
        expect(liga.podio, [300, 100]);
      },
    );
  }
}
