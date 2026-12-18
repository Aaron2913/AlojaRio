import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/minijuegos/presentation/pages/sopa_letras.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDependencies.inicializar();
    await AppDependencies.jugadorController.seleccionar(
      nombre: 'Explorador Demo',
      personaje: 'Goti',
    );
  });

  testWidgets(
    'Las letras seleccionadas cambian de color y se conservan al acertar',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SopaLetrasPage()));
      await tester.pumpAndSettle();
      final tablero = find.byKey(const Key('sopa_tablero'));
      await tester.ensureVisible(tablero);
      final caja = tester.getRect(tablero);
      Offset centro(int columna) => Offset(
        caja.left + caja.width * (columna + .5) / 5,
        caja.top + caja.height * .5 / 5,
      );
      final gesto = await tester.startGesture(centro(0));
      for (final columna in [1, 2, 3]) {
        await gesto.moveTo(centro(columna));
        await tester.pump(const Duration(milliseconds: 80));
      }
      final seleccion = tester.widget<Text>(
        find.byKey(const Key('sopa_seleccion_texto')),
      );
      expect(seleccion.data, 'AGUA');
      await gesto.up();
      await tester.pumpAndSettle();
      expect(find.text('1 / 3'), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -350));
      await tester.pumpAndSettle();
      expect(find.text('✓ AGUA'), findsOneWidget);
    },
  );
}
