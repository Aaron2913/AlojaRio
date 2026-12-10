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
      nombre: 'Prueba', personaje: 'Goti');
  });

  testWidgets('Valida RIO sin esperar las otras dos palabras', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CrucigramaPage()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.ensureVisible(find.byKey(const Key('entrada_crucigrama')));
    await tester.enterText(find.byKey(const Key('entrada_crucigrama')), 'rio');
    await tester.ensureVisible(find.text('COMPROBAR ESTA PALABRA'));
    await tester.tap(find.text('COMPROBAR ESTA PALABRA'));
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('1 DE 3 PALABRAS  ·  +30 💧'), findsOneWidget);
    expect(find.text('REINTENTAR GUARDADO'), findsNothing);
  });
}
