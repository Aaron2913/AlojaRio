import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/jugador/presentation/pages/elegir_personaje.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';
import 'package:alojario/features/inicio/presentation/widgets/barra_navegacion.dart';
import 'package:alojario/features/minijuegos/presentation/pages/sopa_letras.dart';
import 'package:alojario/features/inicio/presentation/widgets/tab_juegos.dart';
import 'package:alojario/features/jugador/domain/entities/resultado_actividad.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';

class _ConReintento extends JugadorController {
  _ConReintento() : super(JugadorRepositoryImpl(JugadorMemoryDataSource()));
  final intentos = <int>[];

  @override
  Future<ResultadoActividad> finalizarTrivia(int puntos) async {
    intentos.add(puntos);
    if (intentos.length == 1) throw Exception('red interrumpida');
    return super.finalizarTrivia(puntos);
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDependencies.inicializar();
  });
  testWidgets('Confirmar compañero elimina pantallas previas del historial', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ElegirPersonaje(nombre: 'Alex')),
    );
    await tester.ensureVisible(find.text('¡VAMOS, GOTI!'));
    await tester.tap(find.text('¡VAMOS, GOTI!'));
    await tester.pumpAndSettle();
    expect(find.byType(Inicio), findsOneWidget);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
    expect(find.byType(ElegirPersonaje), findsNothing);

    await tester.tap(find.byKey(const Key('nav_juegos')));
    await tester.pumpAndSettle();
    expect(find.text('¡Hora de jugar!'), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav_premios')));
    await tester.pumpAndSettle();
    expect(find.text('MIS MEDALLAS'), findsOneWidget);
  });

  testWidgets('Volver de la sopa conserva Inicio y el reintento de trivia', (
    t,
  ) async {
    final control = _ConReintento();
    addTearDown(control.dispose);
    await control.seleccionar(nombre: 'Luz', personaje: 'Goti');
    await t.pumpWidget(
      MaterialApp(
        home: Inicio(
          nombre: 'Luz',
          personaje: 'Goti',
          pestanaInicial: 2,
          control: control,
        ),
      ),
    );
    await t.pumpAndSettle();
    final original = t.state(find.byType(Inicio));
    final navegador = t.state<NavigatorState>(find.byType(Navigator));
    t.widget<TabJuegos>(find.byType(TabJuegos)).abrirJuego('clasica');
    await t.pump(const Duration(milliseconds: 500));
    navegador.pop(4);
    await t.pumpAndSettle();
    expect(find.text('Trivia pendiente de confirmar'), findsOneWidget);
    t.widget<TabJuegos>(find.byType(TabJuegos)).abrirJuego('sopa');
    // La mascota se anima de forma continua. Esperar solo la transición.
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(SopaLetrasNivelesPage), findsOneWidget);
    await t.tap(find.byKey(const Key('nav_premios')));
    await t.pumpAndSettle();
    expect(navegador.canPop(), isFalse);
    expect(t.state(find.byType(Inicio)), same(original));
    expect(find.text('MIS MEDALLAS'), findsOneWidget);
    await t.tap(find.byTooltip('Reintentar'));
    await t.pumpAndSettle();
    expect(control.intentos, [4, 4]);
    expect(control.jugador!.mejorPuntaje, 4);
    expect(find.text('Trivia pendiente de confirmar'), findsNothing);
  });

  testWidgets('la sopa conserva una sola barra inferior', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SopaLetrasNivelesPage()));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(BarraNavegacion), findsOneWidget);
    expect(find.byKey(const Key('nav_juegos')), findsOneWidget);
  });
}
