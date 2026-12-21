import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_theme.dart';
import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:alojario/features/explorar/domain/usecases/buscar_barrios.dart';
import 'package:alojario/features/explorar/presentation/pages/barrios_zona_page.dart';
import 'package:alojario/features/explorar/presentation/pages/historia_barrio_page.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';
import 'package:alojario/features/jugador/domain/entities/jugador.dart';
import 'package:alojario/features/premios/domain/consultar_tienda.dart';
import 'package:alojario/features/premios/presentation/pages/tienda_gotitas.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'fixtures/catalogo.dart';

Finder _clave(String id) => find.byKey(Key(id));

Future<void> _animar(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(milliseconds: 700));
  await t.pump(const Duration(milliseconds: 600));
}

Future<void> _tocar(WidgetTester t, Finder destino) async {
  if (destino.evaluate().isEmpty) {
    final lista = t.state<ScrollableState>(find.byType(Scrollable).first);
    lista.position.jumpTo(lista.position.minScrollExtent);
    await t.pump();
    await t.scrollUntilVisible(
      destino,
      240,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 18,
    );
  }
  await Scrollable.ensureVisible(t.element(destino), alignment: .5);
  await t.pump();
  await t.tap(destino);
  await _animar(t);
}

Future<void> _abrir(WidgetTester t, Widget pagina, {double escala = 1}) async {
  await t.binding.setSurfaceSize(const Size(360, 740));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: pagina,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(escala)),
        child: child!,
      ),
    ),
  );
  await _animar(t);
}

void main() {
  test('La edición publicada determina los nombres, ríos, juegos y zonas', () {
    final datos = catalogoDePrueba();
    final barrio = datos['content']['barrios'][0];
    barrio['nombre'] = 'Jardín del Cóndor';
    barrio['rio'] = 'Río Verde';
    barrio['zonaId'] = 2;
    barrio['juego'] = 'memoria';
    datos['content']['barrios'] = [barrio];
    final c = CatalogoJuego.desdeServidor(datos);
    final buscar = BuscarBarrios(c.barrios, null);
    expect(c.resumenMapa, '1 BARRIO · 1 RÍO');
    expect(buscar.zonas, [2]);
    expect(buscar.rios, ['Río Verde']);
    expect(buscar.juegos, ['memoria']);
    expect(
      buscar
          .buscar(
            '  VERDE   jardi\u0301n CoNdOr Centro ',
            const FiltrosBarrios(),
          )
          .single
          .id,
      barrio['id'],
    );
    expect(buscar.buscar('capuli', const FiltrosBarrios()), isEmpty);
    expect(buscar.buscar('', const FiltrosBarrios(zona: 1)), isEmpty);
  });

  test(
    'Sin publicación no aparecen barrios, juegos ni accesorios de demostración',
    () {
      final datos = catalogoDePrueba();
      datos['content']['barrios'] = [];
      datos['accessories'] = [];
      final c = CatalogoJuego.desdeServidor(datos);
      final buscar = BuscarBarrios(c.barrios, null);
      expect(buscar.buscar('', const FiltrosBarrios()), isEmpty);
      expect(buscar.juegos, isEmpty);
      expect(buscar.rios, isEmpty);
      expect(c.accesorios, isEmpty);
    },
  );

  test('Los ríos compartidos y el progreso se combinan sin duplicados', () {
    final c = CatalogoJuego.desdeServidor(catalogoDePrueba());
    const j = Jugador(
      nombre: 'Sol',
      personaje: 'Goti',
      pasosMapa: {
        'historia_jipiro': [0],
        'historia_puerta_ciudad': [0],
      },
      retosCompletados: ['historia_puerta_ciudad'],
    );
    final b = BuscarBarrios(c.barrios, j);
    expect(b.rios, ['Malacatos', 'Zamora']);
    for (final rio in b.rios) {
      expect(
        b
            .buscar(
              'puerta',
              FiltrosBarrios(
                zona: 2,
                rio: rio,
                avance: AvanceHistoria.completada,
              ),
            )
            .single
            .id,
        'puerta_ciudad',
      );
    }
    expect(
      b
          .buscar(
            'memoria',
            const FiltrosBarrios(
              zona: 3,
              rio: 'Zamora',
              juego: 'memoria',
              avance: AvanceHistoria.enCurso,
            ),
          )
          .single
          .id,
      'jipiro',
    );
    expect(
      b.buscar(
        'jipiro',
        const FiltrosBarrios(avance: AvanceHistoria.pendiente),
      ),
      isEmpty,
    );
    expect(b.buscar('  ', const FiltrosBarrios()), orderedEquals(c.barrios));
  });

  test(
    'El orden y la compra posible usan precios publicados, propiedad y saldo gastable',
    () {
      final datos = catalogoDePrueba();
      datos['accessories'] = [
        {'id': 'sombrero', 'name': 'Sombrero', 'price': 19},
        {'id': 'corona', 'name': 'Corona', 'price': 12},
        {'id': 'gorro', 'name': 'Gorro', 'price': 3},
        {'id': 'mochila', 'name': 'Mochila', 'price': 12},
      ];
      final c = CatalogoJuego.desdeServidor(datos);
      const j = Jugador(
        nombre: 'Sol',
        personaje: 'Goti',
        gotitas: 12,
        puntosLiga: 300,
        accesorios: ['gorro'],
      );
      Iterable<String> ids(VistaTienda vista, OrdenTienda orden) =>
          consultarTienda(
            c.accesorios,
            j,
            vista: vista,
            orden: orden,
          ).map((e) => e.id);
      expect(ids(VistaTienda.comprables, OrdenTienda.menorPrecio), [
        'corona',
        'mochila',
      ]);
      expect(ids(VistaTienda.propios, OrdenTienda.catalogo), ['gorro']);
      expect(ids(VistaTienda.todos, OrdenTienda.mayorPrecio), [
        'sombrero',
        'corona',
        'mochila',
        'gorro',
      ]);
      expect(ids(VistaTienda.todos, OrdenTienda.menorPrecio), [
        'gorro',
        'corona',
        'mochila',
        'sombrero',
      ]);
      expect(ids(VistaTienda.todos, OrdenTienda.catalogo), [
        'sombrero',
        'corona',
        'gorro',
        'mochila',
      ]);
    },
  );

  group('Mapa y tienda', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await AppDependencies.inicializar();
      await AppDependencies.jugadorController.seleccionar(
        nombre: 'Sol',
        personaje: 'Goti',
      );
    });
    testWidgets(
      'Mapa abre la búsqueda y conserva el término y el avance al volver',
      (t) async {
        await _abrir(
          t,
          const Inicio(nombre: 'Sol', personaje: 'Goti', pestanaInicial: 1),
        );
        await _tocar(t, _clave('abrir_buscador'));
        final campo = _clave('buscar_barrio');
        await t.enterText(campo, 'amable maria');
        await t.pump();
        expect(find.text('1 barrio'), findsOneWidget);
        await _tocar(t, _clave('barrio_amable_maria'));
        expect(find.byType(HistoriaBarrioPage), findsOneWidget);
        await _tocar(t, find.text('¡SIGUIENTE DESCUBRIMIENTO!'));
        await t.binding.handlePopRoute();
        await _animar(t);
        expect(t.widget<TextField>(campo).controller!.text, 'amable maria');
        expect(find.textContaining('En curso'), findsOneWidget);
        await _tocar(t, find.byTooltip('Actualizar catálogo'));
        expect(t.widget<TextField>(campo).controller!.text, 'amable maria');
        expect(find.textContaining('En curso'), findsOneWidget);
        await _tocar(t, find.byTooltip('Borrar búsqueda'));
        expect(find.text('13 barrios'), findsOneWidget);
      },
    );
    testWidgets(
      'Combina filtros, cancela sin aplicar y limpia cuando no hay coincidencias',
      (t) async {
        await _abrir(t, const BarriosZonaPage(), escala: 1.4);
        await _tocar(t, _clave('filtros_barrios'));
        await _tocar(t, find.text('Zona Norte'));
        await _tocar(t, find.text('Zamora'));
        await _tocar(t, find.text('Memoria'));
        expect(find.text('Ver 2 barrios'), findsOneWidget);
        await _tocar(t, _clave('aplicar_filtros'));
        expect(find.text('2 barrios'), findsOneWidget);
        await _tocar(t, _clave('filtros_barrios'));
        await _tocar(t, find.text('Malacatos'));
        await _tocar(t, find.byTooltip('Cerrar filtros'));
        expect(find.text('2 barrios'), findsOneWidget);
        await t.enterText(_clave('buscar_barrio'), 'capuli');
        await t.pump();
        expect(find.textContaining('No encontramos barrios'), findsOneWidget);
        await _tocar(t, find.text('Limpiar todo'));
        expect(find.text('13 barrios'), findsOneWidget);
        expect(
          t.widget<TextField>(_clave('buscar_barrio')).controller!.text,
          isEmpty,
        );
      },
    );
    testWidgets('La tienda ordena precios y recupera el orden al limpiar', (
      t,
    ) async {
      await _abrir(t, const TiendaGotitasPage());
      await _tocar(t, _clave('orden_tienda'));
      await _tocar(t, find.text('Mayor precio primero').last);
      expect(
        t.getTopLeft(_clave('icono_tienda_mochila')).dy,
        lessThan(t.getTopLeft(_clave('icono_tienda_sombrero')).dy),
      );
      await _tocar(t, find.text('Limpiar filtros'));
      expect(
        t.getTopLeft(_clave('icono_tienda_sombrero')).dy,
        lessThan(t.getTopLeft(_clave('icono_tienda_mochila')).dy),
      );
    });
    testWidgets(
      'Tras comprar con el saldo justo el accesorio cambia a Mis accesorios',
      (t) async {
        final c = AppDependencies.jugadorController;
        await c.otorgar(actividad: 'prueba', cantidad: 65);
        await _abrir(t, const TiendaGotitasPage());
        await _tocar(t, _clave('tienda_comprables'));
        await _tocar(t, _clave('icono_tienda_sombrero'));
        await _tocar(t, find.text('Canjear'));
        expect(c.gotitas, 0);
        expect(find.textContaining('No hay accesorios nuevos'), findsOneWidget);
        await _tocar(t, _clave('tienda_propios'));
        expect(_clave('icono_tienda_sombrero'), findsOneWidget);
        await _tocar(t, find.text('Limpiar filtros'));
        expect(_clave('icono_tienda_mochila'), findsOneWidget);
      },
    );
  });
}
