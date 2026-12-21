import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/jugador/presentation/pages/nombre_heroe.dart';
import 'package:alojario/features/jugador/presentation/pages/elegir_personaje.dart';
import 'package:alojario/features/inicio/presentation/widgets/tab_mapa.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDependencies.inicializar();
  });
  testWidgets('Las sugerencias rellenan el nombre del héroe', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: NombreHeroe()));
    await tester.ensureVisible(find.text('⚡ SÚPER MATEO'));
    await tester.tap(find.text('⚡ SÚPER MATEO'));
    await tester.pump();

    final campo = tester.widget<TextField>(
      find.byKey(const Key('campo_nombre_heroe')),
    );
    expect(campo.controller!.text, 'Súper Mateo');
    await tester.ensureVisible(find.byKey(const Key('siguiente_nombre')));
    await tester.tap(find.byKey(const Key('siguiente_nombre')));
    await tester.pumpAndSettle();
    expect(find.byType(ElegirPersonaje), findsOneWidget);
  });

  testWidgets('Al tocar Tuga, su tarjeta pasa a la selección azul', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ElegirPersonaje(nombre: 'Alex')),
    );
    expect(
      find.byKey(const ValueKey('tarjeta_seleccionada_Goti')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('seleccionar_Tuga')));
    await tester.tap(find.byKey(const Key('seleccionar_Tuga')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('tarjeta_seleccionada_Tuga')),
      findsOneWidget,
    );
    expect(find.text('¡VAMOS, TUGA!'), findsOneWidget);
    expect(find.byKey(const Key('seleccionar_Goti')), findsOneWidget);
  });

  testWidgets('Mapa agrupa las opciones secundarias', (tester) async {
    var masAventuras = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TabMapa(
            control: AppDependencies.jugadorController,
            abrirBuscador: () {},
            abrirMapa: () {},
            abrirExplorar: () {},
            abrirZonas: () {},
            abrirMisiones: () => masAventuras++,
            abrirReto: () {},
            abrirRio: () {},
            abrirSur: () {},
            abrirCentro: () {},
            abrirNorte: () {},
          ),
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const Key('mostrar_mas_aventuras')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Mapa de misiones'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Mapa de misiones'));
    expect(masAventuras, 1);
  });
}
