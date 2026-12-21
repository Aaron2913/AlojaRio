import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';
import 'package:alojario/features/inicio/presentation/widgets/tab_juegos.dart';
import 'package:alojario/features/limpieza/presentation/pages/limpia_rio.dart';
import 'package:alojario/features/limpieza/presentation/state/limpieza_controller.dart';
import 'package:alojario/features/trivia/presentation/pages/trivia_niveles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDependencies.inicializar();
    await AppDependencies.jugadorController.seleccionar(
      nombre: 'Luna',
      personaje: 'Tuga',
    );
  });

  Future<void> tocar(WidgetTester tester, Finder destino) async {
    if (destino.evaluate().isEmpty) {
      await tester.scrollUntilVisible(
        destino,
        140,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await tester.ensureVisible(destino);
    await tester.pump();
    await tester.tap(destino);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 550));
  }

  testWidgets(
    'De Inicio a los cinco niveles, con salida segura, repetición y regreso',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const MaterialApp(
          home: Inicio(nombre: 'Luna', personaje: 'Tuga'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await tocar(tester, find.text('¡JUGAR!'));
      const metas = [6, 8, 12, 15, 18];
      const premios = [10, 15, 20, 25, 30];
      final control = AppDependencies.jugadorController;
      for (var nivel = 1; nivel <= 5; nivel++) {
        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.widget<LimpiaRio>(find.byType(LimpiaRio)).nivel, nivel);
        final objetivo = metas[nivel - 1];
        final tablero = LimpiezaController(
          disponibles: CatalogoJuego.demo.residuos,
          nivel: nivel,
        );
        final fichas = tablero.tablero
            .map((r) => find.byKey(ValueKey('residuo_${r.id}')))
            .toList();
        tablero.dispose();
        expect(fichas, hasLength(objetivo));
        final rects = fichas.map(tester.getRect).toList();
        for (var i = 0; i < rects.length; i++) {
          final rect = rects[i];
          expect(rect.left, greaterThanOrEqualTo(0));
          expect(rect.right, lessThanOrEqualTo(360));
          expect(rect.height, greaterThanOrEqualTo(48));
          expect(rects.take(i).any(rect.overlaps), isFalse);
        }
        expect(find.text('0 / $objetivo'), findsOneWidget);
        for (var i = 0; i < fichas.length; i++) {
          expect(find.byKey(const Key('guardar_limpieza')), findsNothing);
          await tocar(tester, fichas[i]);
          if (nivel == 1 && i == 0) {
            await tester.binding.handlePopRoute();
            await tester.pump(const Duration(milliseconds: 400));
            await tocar(tester, find.text('Seguir jugando'));
            expect(find.text('1 / 6'), findsOneWidget);
          }
        }
        await tocar(tester, find.byKey(const Key('guardar_limpieza')));
        expect(
          find.textContaining('+${premios[nivel - 1]} gotitas!'),
          findsOneWidget,
        );
        expect(control.jugador!.actividadesCompletadas, nivel);
        expect(control.estrellas, nivel);
        if (nivel == 1) {
          expect(control.jugador!.misionCompletada, isTrue);
          await tocar(tester, find.text('Volver a limpiar'));
          for (final ficha in fichas) {
            await tocar(tester, ficha);
          }
          await tocar(tester, find.byKey(const Key('guardar_limpieza')));
          expect(find.textContaining('Ya habías cobrado'), findsOneWidget);
          expect(control.gotitas, 10);
          await tocar(tester, find.text('Volver'));
          await tocar(tester, find.byKey(const Key('nav_juegos')));
          await tocar(tester, find.text('Limpia el río'));
        } else if (nivel < 5) {
          await tocar(tester, find.text('SIGUIENTE NIVEL'));
        }
      }
      expect(control.gotitas, 100);
      expect(find.text('SIGUIENTE NIVEL'), findsNothing);
      await tocar(tester, find.text('Volver'));
      expect(find.byType(LimpiaRio), findsNothing);
      expect(find.byType(TabJuegos), findsOneWidget);
      expect(find.text('Limpia el río').hitTestable(), findsOneWidget);
      expect(find.text('Completado ✓'), findsOneWidget);
      // El catálogo conserva su posición al volver del juego.
      await tester.drag(find.byType(ListView), const Offset(0, 500));
      await tester.pumpAndSettle();
      expect(find.text('¡Hora de jugar!'), findsOneWidget);
      expect(find.text('100'), findsOneWidget);
    },
  );

  testWidgets('El catálogo ofrece el premio pendiente y marca lo ya cobrado', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TabJuegos(
            control: AppDependencies.jugadorController,
            abrirJuego: (_) {},
            completadas: const [
              'limpia_rio_nivel_1',
              'trivia_agua',
              'sopa_letras_nivel_1',
            ],
          ),
        ),
      ),
    );
    String premio(String nombre) => tester
        .widgetList<TarjetaJuego>(find.byType(TarjetaJuego))
        .singleWhere((j) => j.titulo == nombre)
        .premio;
    expect(premio('Limpia el río'), '+15 💧');
    expect(premio('Sopa de letras'), '+20 💧');
    expect(premio('Mito o verdad'), '+10 💧');
    expect(premio('Trivia clásica'), 'Completado ✓');
  });

  testWidgets('La trivia bloqueada no se abre', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: TriviaNivelesPage()));
    await tester.pump(const Duration(milliseconds: 600));
    await tocar(tester, find.textContaining('NIVEL 02'));
    expect(find.byType(TriviaNivelPage), findsNothing);
    await tocar(tester, find.textContaining('NIVEL 01'));
    expect(find.byType(TriviaNivelPage), findsOneWidget);
  });

  testWidgets(
    'El tablero de 18 objetos se adapta al girar y al ampliar el texto',
    (tester) async {
      addTearDown(() => tester.binding.setSurfaceSize(null));
      // Este caso también se ejecuta aislado. Desbloquear el tablero de 18 residuos.
      final control = AppDependencies.jugadorController;
      for (int n = 1; n < 5; n++) {
        if (!control.completo(JuegoNivel.limpieza.actividad(n))) {
          await control.completarNivel(JuegoNivel.limpieza, n);
        }
      }
      for (final size in const [
        Size(320, 640),
        Size(640, 320),
        Size(1024, 768),
      ]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.4)),
              child: child!,
            ),
            home: const LimpiaRio(nivel: 5),
          ),
        );
        await tester.pump(const Duration(milliseconds: 600));
        final fichas = find.byWidgetPredicate(
          (w) =>
              w is InkWell &&
              w.key is ValueKey<String> &&
              (w.key as ValueKey<String>).value.startsWith('residuo_'),
        );
        // La lista crea el tablero bajo demanda al desplazar la cabecera.
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('residuo_botella')),
          100,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pump();
        expect(fichas, findsNWidgets(18), reason: 'Tamaño $size');
        for (var i = 0; i < 18; i++) {
          expect(
            tester.getRect(fichas.at(i)).right,
            lessThanOrEqualTo(size.width),
          );
        }
        expect(tester.takeException(), isNull);
      }
    },
  );
}
