import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/jugador/presentation/pages/elegir_personaje.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';
import 'package:alojario/features/inicio/presentation/widgets/barra_navegacion.dart';
import 'package:alojario/features/minijuegos/presentation/pages/sopa_letras.dart';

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

  testWidgets('la sopa conserva una sola barra inferior', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SopaLetrasNivelesPage()));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(BarraNavegacion), findsOneWidget);
    expect(find.byKey(const Key('nav_juegos')), findsOneWidget);
  });
}
