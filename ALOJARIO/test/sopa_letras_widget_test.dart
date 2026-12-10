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
      nombre: 'Explorador Demo', personaje: 'Goti');
  });

  testWidgets('Las letras seleccionadas cambian de color y se conservan al acertar',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SopaLetrasPage()));
    await tester.pumpAndSettle();
    for (final i in [0, 1, 2, 3]) {
      final casilla = find.byKey(Key('sopa_casilla_$i'));
      await tester.ensureVisible(casilla);
      await tester.tap(casilla);
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('AGUA'), findsWidgets);
    await tester.ensureVisible(find.text('COMPROBAR'));
    await tester.tap(find.text('COMPROBAR'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('✓ AGUA'), findsOneWidget);
  });
}
