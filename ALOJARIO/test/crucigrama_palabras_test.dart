import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/minijuegos/presentation/pages/crucigrama.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDependencies.inicializar();
    await AppDependencies.jugadorController.seleccionar(
      nombre: 'Prueba',
      personaje: 'Goti',
    );
  });

  testWidgets('Valida RIO sin esperar las otras dos palabras', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CrucigramaPage()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.scrollUntilVisible(
      find.byKey(const Key('entrada_crucigrama')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const Key('entrada_crucigrama')), 'rio');
    await tester.scrollUntilVisible(
      find.text('COMPROBAR ESTA PALABRA'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('COMPROBAR ESTA PALABRA'));
    await tester.pump(const Duration(milliseconds: 450));
    await tester.scrollUntilVisible(
      find.text('1 DE 3 PALABRAS · NIVEL 1 · +10 💧'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('1 DE 3 PALABRAS · NIVEL 1 · +10 💧'), findsOneWidget);
    expect(find.text('REINTENTAR GUARDADO'), findsNothing);
  });
}
