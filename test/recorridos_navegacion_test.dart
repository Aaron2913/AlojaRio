import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/explorar/presentation/pages/aventura_pages.dart';
import 'package:alojario/features/explorar/presentation/pages/barrios_zona_page.dart';
import 'package:alojario/features/explorar/presentation/pages/historia_barrio_page.dart';
import 'package:alojario/features/explorar/presentation/pages/mapa_magico.dart';
import 'package:alojario/features/explorar/presentation/pages/sector_tebaida.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';
import 'package:alojario/features/inicio/presentation/widgets/barra_navegacion.dart';
import 'package:alojario/features/inicio/presentation/widgets/tab_mapa.dart';
import 'package:alojario/features/jugador/presentation/pages/elegir_personaje.dart';
import 'package:alojario/features/jugador/presentation/pages/nombre_heroe.dart';
import 'package:alojario/features/jugador/presentation/pages/perfil_jugador.dart';
import 'package:alojario/features/minijuegos/presentation/pages/crucigrama.dart';
import 'package:alojario/features/onboarding/presentation/pages/bienvenida.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';

Future<void> _animar(WidgetTester t) async {
  // Los mapas y las mascotas mantienen animaciones activas.
  await t.pump();
  await t.pump(const Duration(milliseconds: 750));
  await t.pump(const Duration(milliseconds: 550));
  await t.pump();
}

Future<void> _mostrar(WidgetTester t, Finder destino) async {
  if (destino.evaluate().isEmpty) {
    final lista = t.state<ScrollableState>(find.byType(Scrollable).first);
    lista.position.jumpTo(0);
    await t.pump();
    await t.scrollUntilVisible(
      destino,
      270,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 10,
    );
  }
  if (destino.hitTestable().evaluate().isEmpty) {
    await Scrollable.ensureVisible(t.element(destino), alignment: .5);
  }
  await t.pump();
}

Future<void> _tocar(WidgetTester t, Finder destino) async {
  await _mostrar(t, destino);
  await t.tap(destino);
  await _animar(t);
}

Future<void> _volver(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await _animar(t);
}

Future<void> _inicio(WidgetTester t, int indice) async {
  await t.binding.setSurfaceSize(const Size(430, 860));
  addTearDown(() => t.binding.setSurfaceSize(null));
  await AppDependencies.jugadorController.seleccionar(
    nombre: 'Ana',
    personaje: 'Goti',
  );
  await t.pumpWidget(
    MaterialApp(
      home: Inicio(nombre: 'Ana', personaje: 'Goti', pestanaInicial: indice),
    ),
  );
  await _animar(t);
}

Finder _clave(String nombre) => find.byKey(Key(nombre));
int _activa(WidgetTester t) =>
    t.widget<BarraNavegacion>(find.byType(BarraNavegacion)).seleccionado;

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDependencies.inicializar();
  });

  testWidgets(
    'Registro evita doble apertura, protege el apodo y elimina el historial al confirmar',
    (t) async {
      await t.pumpWidget(const MaterialApp(home: Bienvenida()));
      final iniciar = find.text('¡COMENZAR AVENTURA!');
      await t.ensureVisible(iniciar);
      final punto = t.getCenter(iniciar);
      await t.tapAt(punto);
      await t.tapAt(punto);
      await _animar(t);
      expect(find.byType(NombreHeroe, skipOffstage: false), findsOneWidget);
      await t.enterText(_clave('campo_nombre_heroe'), 'Sol');
      await t.pump();
      await _volver(t);
      await _tocar(t, find.text('Seguir editando'));
      expect(
        t.widget<TextField>(_clave('campo_nombre_heroe')).controller!.text,
        'Sol',
      );
      await _tocar(t, _clave('siguiente_nombre'));
      expect(find.byType(ElegirPersonaje), findsOneWidget);
      await _tocar(t, _clave('seleccionar_Tuga'));
      await _volver(t);
      await _tocar(t, find.text('Descartar'));
      expect(find.byType(NombreHeroe), findsOneWidget);
      expect(
        t.widget<TextField>(_clave('campo_nombre_heroe')).controller!.text,
        'Sol',
      );
      await _tocar(t, _clave('siguiente_nombre'));
      await _tocar(t, find.text('¡VAMOS, GOTI!'));
      expect(find.byType(Inicio), findsOneWidget);
      expect(t.state<NavigatorState>(find.byType(Navigator)).canPop(), isFalse);
      expect(AppDependencies.jugadorController.jugador!.nombre, 'Sol');
    },
  );

  testWidgets(
    'Perfil protege apodo y compañero ante Atrás, actualizar y cambio de pestaña',
    (t) async {
      await _inicio(t, 3);
      await _tocar(t, find.text('Mi perfil'));
      await _tocar(t, find.text('Editar apodo'));
      await t.enterText(_clave('nuevo_apodo'), 'Luna');
      await t.pump();
      await _tocar(t, find.text('Cancelar'));
      await _tocar(t, find.text('Seguir editando'));
      await _tocar(t, find.text('Guardar'));
      expect(find.text('Luna'), findsOneWidget);
      await _tocar(t, _clave('mascota_Tuga'));
      await _volver(t);
      await _tocar(t, find.text('Seguir editando'));
      await _tocar(t, find.byTooltip('Actualizar perfil'));
      await _tocar(t, find.text('Seguir editando'));
      await _tocar(t, _clave('nav_mapa'));
      await _tocar(t, find.text('Descartar'));
      expect(_activa(t), 1);
      expect(find.byType(PerfilJugadorPage), findsNothing);
      expect(AppDependencies.jugadorController.jugador!.personaje, 'Goti');
      await _tocar(t, _clave('nav_inicio'));
      expect(find.textContaining('¡Hola, Luna!'), findsOneWidget);
    },
  );

  testWidgets(
    'Mapa conserva la expansión y el desplazamiento de cada pestaña',
    (t) async {
      await _inicio(t, 1);
      await _tocar(t, _clave('mostrar_mas_aventuras'));
      await t.ensureVisible(find.text('Conoce el río'));
      await t.pump();
      double posicion() => t
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(TabMapa),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position
          .pixels;
      final antes = posicion();
      expect(antes, greaterThan(0));
      await _tocar(t, _clave('nav_juegos'));
      await _tocar(t, _clave('nav_mapa'));
      expect(posicion(), closeTo(antes, 1));
      expect(find.text('Mapa de misiones'), findsOneWidget);
      await _tocar(t, find.text('Mapa de misiones'));
      expect(find.byType(MapaMisionesPage), findsOneWidget);
      await _tocar(t, find.text('EXPLORAR LA ZONA CENTRO'));
      expect(t.widget<BarriosZonaPage>(find.byType(BarriosZonaPage)).zonaId, 2);
      await _volver(t);
      await _tocar(t, find.text('ZONA SUR · TEBAIDA'));
      expect(find.byType(SectorTebaidaPage), findsOneWidget);
      await _tocar(t, _clave('nav_mapa'));
      expect(posicion(), closeTo(antes, 1));
      expect(t.state<NavigatorState>(find.byType(Navigator)).canPop(), isFalse);
    },
  );

  testWidgets(
    'Mapa mágico lleva a las tres zonas, historia y juego, sin duplicar rutas',
    (t) async {
      await _inicio(t, 1);
      await _tocar(t, _clave('mapa_infantil_abrir'));
      expect(find.byType(MapaMagico), findsOneWidget);
      for (final zona in [1, 2, 3]) {
        await _tocar(t, _clave('zona_$zona'));
        await _animar(t);
        expect(
          t.widget<BarriosZonaPage>(find.byType(BarriosZonaPage)).zonaId,
          zona,
        );
        if (zona == 3) {
          final b = AppDependencies.catalogo.barrios.firstWhere(
            (e) => e.zonaId == zona,
          );
          await _tocar(t, _clave('barrio_${b.id}'));
          expect(find.byType(HistoriaBarrioPage), findsOneWidget);
          for (var i = 1; i < b.escenas.length; i++) {
            await _tocar(t, find.text('¡SIGUIENTE DESCUBRIMIENTO!'));
          }
          await _tocar(t, find.text(b.respuestaCorrecta ? '¡SÍ!' : '¡NO!'));
          await _tocar(t, find.text('¡JUGAR Y AYUDAR AL RÍO!'));
          expect(
            AppDependencies.jugadorController.completo('historia_${b.id}'),
            isTrue,
          );
          expect(
            find.byType(HistoriaBarrioPage, skipOffstage: false),
            findsNothing,
          );
          await _volver(t);
          expect(find.byType(BarriosZonaPage), findsOneWidget);
        }
        await _volver(t);
        expect(find.byType(MapaMagico), findsOneWidget);
      }
      await _tocar(t, find.byTooltip('Volver'));
      expect(_activa(t), 1);
      expect(find.byType(Inicio), findsOneWidget);
    },
  );

  testWidgets(
    'Juegos conserva la pestaña de origen y el borrador entre pistas',
    (t) async {
      await _inicio(t, 2);
      await _tocar(t, find.text('Guardianes de Sauces Norte'));
      expect(_activa(t), 2);
      await _volver(t);
      await _tocar(t, find.text('Crucigrama'));
      expect(find.byType(CrucigramaPage), findsOneWidget);
      final entrada = _clave('entrada_crucigrama');
      await _mostrar(t, entrada);
      await t.enterText(entrada, 'AG');
      await t.pump();
      await _tocar(t, _clave('pista_1'));
      await _tocar(t, _clave('pista_0'));
      await _mostrar(t, entrada);
      expect(t.widget<TextField>(entrada).controller!.text, 'AG');
      await _volver(t);
      expect(find.textContaining('todavía no has comprobado'), findsOneWidget);
      await _tocar(t, find.text('Seguir jugando'));
      await _volver(t);
      await _tocar(t, find.text('Salir'));
      expect(_activa(t), 2);
    },
  );

  testWidgets(
    'Las rutas alternativas de exploración vuelven a la misma pestaña',
    (t) async {
      await _inicio(t, 1);
      await _tocar(t, _clave('mostrar_mas_aventuras'));
      await _tocar(t, find.text('Guía para explorar'));
      await _tocar(t, find.text('ABRIR MAPA MÁGICO'));
      expect(find.byType(MapaMagico), findsOneWidget);
      await _volver(t);
      await _volver(t);
      await _tocar(t, find.text('Ver todas las zonas'));
      await _tocar(t, find.text('01 · ZONA SUR'));
      expect(t.widget<BarriosZonaPage>(find.byType(BarriosZonaPage)).zonaId, 1);
      await _volver(t);
      await _volver(t);
      await _tocar(t, find.text('Reto del sector'));
      expect(find.text('¡VER MI MISIÓN!'), findsNothing);
      await _tocar(t, find.text('¿Cómo puedes ayudar?'));
      expect(find.text('¿Qué harías tú?'), findsOneWidget);
      await _volver(t);
      await _volver(t);
      await _tocar(t, find.text('Conoce el río'));
      await _tocar(t, find.text('Conoce tu río'));
      for (final _ in AppDependencies.catalogo.episodios.skip(1)) {
        await _tocar(t, find.text('SIGUIENTE ÉPOCA'));
      }
      await _tocar(t, find.text('¡APRENDE VIAJANDO!'));
      expect(find.text('¡Recorrido guardado!'), findsOneWidget);
      expect(
        AppDependencies.jugadorController.completo('viaje_pasado'),
        isTrue,
      );
      await _tocar(t, find.text('VOLVER'));
      expect(find.byType(ExploraRioPage), findsOneWidget);
      await _tocar(t, find.text('Busca la naturaleza'));
      expect(find.byType(ExploraZonasPage), findsOneWidget);
      await _volver(t);
      await _tocar(t, find.text('Cuida el agua'));
      expect(find.byType(RetoDelSectorPage), findsOneWidget);
      await _tocar(t, _clave('nav_mapa'));
      expect(_activa(t), 1);
      expect(t.state<NavigatorState>(find.byType(Navigator)).canPop(), isFalse);
    },
  );

  testWidgets(
    'Premios abre tienda y liga y permite regresar por botón y flecha',
    (t) async {
      await _inicio(t, 3);
      await _tocar(t, find.text('Tienda de gotitas'));
      expect(_activa(t), 3);
      await _tocar(t, find.text('LISTO'));
      expect(find.byType(Inicio), findsOneWidget);
      await _tocar(t, find.text('Liga Río Cristalino'));
      expect(find.text('¡Compite cuidando el agua!'), findsOneWidget);
      expect(_activa(t), 3);
      await _tocar(t, find.byTooltip('Volver'));
      expect(_activa(t), 3);
      expect(t.state<NavigatorState>(find.byType(Navigator)).canPop(), isFalse);
    },
  );

  testWidgets(
    'Río de hoy lleva a los cuatro retos y vuelve al mapa sin pantallas intermedias',
    (t) async {
      await _inicio(t, 0);
      await _tocar(t, find.text('Ver río'));
      expect(_activa(t), 0);
      await _tocar(t, find.text('ABRIR HISTORIA'));
      await _volver(t);
      await _tocar(t, find.text('¡HACER UNA MISIÓN!'));
      await _tocar(t, find.text('1 · Conoce el lugar'));
      final c = AppDependencies.catalogo;
      for (final item in c.descubre) {
        await _tocar(t, find.text(item.$1));
      }
      await _tocar(t, find.text('SIGUIENTE RETO'));
      for (final item in c.recoge) {
        await _tocar(t, find.text(item.$1));
      }
      await _tocar(t, find.text('SIGUIENTE RETO'));
      for (final item in c.album) {
        await _tocar(t, find.text(item.$1));
      }
      await _tocar(t, find.text('¡ÚLTIMO RETO!'));
      final correcto = c.ayuda.singleWhere((v) => v.$3 == c.ayudaPregunta.$3);
      await _tocar(t, find.text('${correcto.$1}  ${correcto.$2}'));
      await _tocar(t, find.text('¡VER MI MISIÓN!'));
      expect(
        AppDependencies.jugadorController.completo(RetoSector.mision.id),
        isTrue,
      );
      await _tocar(t, find.text('VOLVER AL MAPA'));
      expect(_activa(t), 1);
      expect(t.state<NavigatorState>(find.byType(Navigator)).canPop(), isFalse);
    },
  );
}
