import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/main.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDependencies.inicializar();
  });
  testWidgets('ALOJARIO muestra splash y luego bienvenida', (tester) async {
    await tester.pumpWidget(const AlojarioApp());
    expect(find.text('Preparando tu aventura…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('¡COMENZAR AVENTURA!'), findsOneWidget);
  });
}
