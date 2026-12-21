import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/minijuegos/presentation/pages/crucigrama.dart';
import 'package:alojario/features/minijuegos/presentation/pages/memoria_parejas.dart';
import 'package:alojario/features/minijuegos/presentation/pages/mito_verdad.dart';
import 'package:alojario/features/minijuegos/presentation/pages/clasifica_residuos.dart';
import 'package:alojario/features/minijuegos/presentation/pages/tablero_sopa_page.dart';
import 'package:alojario/features/limpieza/presentation/pages/limpia_rio.dart';
import 'package:alojario/features/trivia/presentation/pages/trivia.dart';
import 'package:alojario/features/trivia/presentation/pages/trivia_niveles.dart';
import 'package:alojario/features/sauces_norte/presentation/pages/guardianes_sauces_norte.dart';
import 'package:alojario/features/onboarding/presentation/pages/splash_page.dart';
import 'package:alojario/core/theme/app_theme.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/features/explorar/presentation/pages/mapa_magico.dart';
import 'package:alojario/features/explorar/presentation/widgets/dos_rios_animados.dart';
import 'package:alojario/features/explorar/presentation/pages/barrios_zona_page.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';
import 'package:alojario/features/jugador/presentation/pages/elegir_personaje.dart';
import 'package:alojario/features/jugador/presentation/pages/nombre_heroe.dart';
import 'package:alojario/features/jugador/presentation/pages/perfil_jugador.dart';
import 'package:alojario/features/onboarding/presentation/pages/bienvenida.dart';
import 'package:alojario/features/premios/presentation/pages/tienda_gotitas.dart';
import 'package:alojario/features/retos/presentation/pages/retos_sector.dart';

Future<void> _abrir(
  WidgetTester t,
  Widget vista, {
  Size tamano = const Size(320, 568),
  double escala = 1.4,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = tamano;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light.copyWith(platform: TargetPlatform.android),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(escala)),
        child: child!,
      ),
      home: vista,
    ),
  );
  await t.pump(const Duration(seconds: 1));
  await t.pump(const Duration(seconds: 1));
}

Future<void> _recorrer(WidgetTester t) async {
  final listas = find.byType(Scrollable);
  if (listas.evaluate().isEmpty) return;
  final posicion = t.state<ScrollableState>(listas.first).position;
  for (var i = 0; i < 35 && posicion.extentAfter > 1; i++) {
    posicion.jumpTo(
      (posicion.pixels + posicion.viewportDimension * .75).clamp(
        0,
        posicion.maxScrollExtent,
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 700));
  }
  expect(posicion.extentAfter, lessThanOrEqualTo(1));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDependencies.inicializar();
    await AppDependencies.jugadorController.seleccionar(
      nombre: 'Guardiana del río Zamora',
      personaje: 'Goti',
    );
  });
  final vistas = <String, Widget>{
    'bienvenida': const Bienvenida(),
    'apodo': const NombreHeroe(),
    'compañero': const ElegirPersonaje(nombre: 'Sol'),
    for (int i = 0; i < 4; i++)
      'pestaña $i': Inicio(nombre: 'Sol', personaje: 'Goti', pestanaInicial: i),
    'perfil': const PerfilJugadorPage(),
    'tienda': const TiendaGotitasPage(),
    'mapa': const MapaMagico(),
    'barrios': const BarriosZonaPage(zonaId: 1),
    'descubre': const DescubreElementosPage(),
    'recoge': const RecogeYLimpiaPage(),
    'álbum': const AlbumNaturalezaPage(),
    'ayuda': const ComoAyudarPage(),
    'crucigrama': const CrucigramaPage(),
    'memoria': const MemoriaParejasPage(),
    'mito': const MitoVerdadPage(),
    'clasificación': const ClasificaResiduosPage(),
    'sopa': const SopaLetrasPage(),
    'limpieza': const LimpiaRio(),
    'trivia': const Trivia(),
    'trivia por nivel': const TriviaNivelPage(nivel: 1),
    'Sauces Norte': const GuardianesSaucesNortePage(),
  };
  for (final vista in vistas.entries) {
    testWidgets('Android compacto con texto ampliado · ${vista.key}', (
      t,
    ) async {
      await _abrir(t, vista.value);
      await _recorrer(t);
    });
  }
  testWidgets('Apodo con teclado, error en línea y envío desde Android', (
    t,
  ) async {
    await _abrir(t, const NombreHeroe(), escala: 1.2);
    final campo = find.byKey(const Key('campo_nombre_heroe'));
    await t.ensureVisible(campo);
    await t.showKeyboard(campo);
    t.view.viewInsets = const FakeViewPadding(bottom: 258);
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pump();
    expect(find.text('Elige un apodo de 1 a 24 caracteres.'), findsOneWidget);
    await t.enterText(campo, 'Luna');
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Elige un apodo de 1 a 24 caracteres.'), findsNothing);
    expect(
      t.getBottomRight(find.byType(EditableText)).dy,
      lessThanOrEqualTo(310),
    );
    await t.testTextInput.receiveAction(TextInputAction.done);
    t.view.resetViewInsets();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(ElegirPersonaje), findsOneWidget);
  });

  testWidgets('La barra en tableta conserva cuatro controles identificables', (
    t,
  ) async {
    await _abrir(
      t,
      vistas['pestaña 0']!,
      tamano: const Size(1280, 800),
      escala: 1,
    );
    for (final nombre in ['Inicio', 'Mapa', 'Juegos', 'Premios']) {
      final boton = find.bySemanticsLabel('Pestaña $nombre');
      expect(boton, findsOneWidget);
      expect(t.getSize(boton).height, greaterThanOrEqualTo(48));
    }
    expect(
      t.getSize(find.byType(ListView).first).width,
      lessThanOrEqualTo(760),
    );
    await expectLater(t, meetsGuideline(androidTapTargetGuideline));
    await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
  });

  testWidgets(
    'En horizontal se puede salir del formulario y cancelar el descarte',
    (t) async {
      await _abrir(
        t,
        const NombreHeroe(),
        tamano: const Size(640, 320),
        escala: 1.4,
      );
      await t.enterText(find.byType(TextField), 'Sol');
      await t.pump();
      await t.binding.handlePopRoute();
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      final seguir = find.text('Seguir editando');
      await t.ensureVisible(seguir);
      await t.tap(seguir);
      await t.pumpAndSettle();
      expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text,
        'Sol',
      );
    },
  );

  testWidgets(
    'La carga de inicio distingue red y error general sin filtrar detalles',
    (t) async {
      var intentos = 0;
      await _abrir(
        t,
        SplashPage(
          inicializar: () async {
            if (++intentos == 1) throw AppException.conexion;
            throw Exception('detalle interno');
          },
        ),
        tamano: const Size(390, 844),
        escala: 1,
      );
      expect(find.text('Sin conexión'), findsOneWidget);
      await t.ensureVisible(find.text('Reintentar'));
      await t.tap(find.text('Reintentar'));
      await t.pump();
      await t.pump();
      expect(find.text('Algo salió mal'), findsOneWidget);
      expect(find.textContaining('detalle interno'), findsNothing);
      await t.pumpWidget(const SizedBox.shrink());
    },
  );

  test('Contraste de los textos principales sobre fondos del juego', () {
    void comprobar(Color tinta, Color fondo) {
      final proporcion =
          (fondo.computeLuminance() + .05) / (tinta.computeLuminance() + .05);
      expect(
        proporcion,
        greaterThanOrEqualTo(4.5),
        reason: '$tinta sobre $fondo',
      );
    }

    for (final fondo in [
      AppColors.azulRio,
      AppColors.naturaleza,
      AppColors.juegos,
      AppColors.recompensa,
      AppColors.crema,
      AppColors.fondo,
      Colors.white,
    ]) {
      comprobar(AppColors.texto, fondo);
    }
    for (final fondo in [
      AppColors.crema,
      AppColors.fondo,
      AppColors.recompensa,
      Colors.white,
    ]) {
      comprobar(AppColors.azulOscuro, fondo);
    }
  });

  testWidgets(
    'Editar el apodo permite escribir y guardar con teclado visible',
    (t) async {
      await _abrir(
        t,
        const PerfilJugadorPage(),
        tamano: const Size(360, 640),
        escala: 1.3,
      );
      final editar = find.text('Editar apodo');
      await t.ensureVisible(editar);
      await t.tap(editar);
      await t.pump();
      await t.pump(const Duration(milliseconds: 450));
      t.view.viewInsets = const FakeViewPadding(bottom: 270);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      final campo = find.byKey(const Key('nuevo_apodo'));
      await t.enterText(campo, 'Luna');
      await t.pump();
      expect(find.text('Guardar').hitTestable(), findsOneWidget);
      await t.tap(find.text('Guardar'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(AppDependencies.jugadorController.jugador!.nombre, 'Luna');
    },
  );

  testWidgets(
    'Texto al doble en móvil mantiene el acceso a las cuatro pestañas',
    (t) async {
      await _abrir(
        t,
        vistas['pestaña 0']!,
        tamano: const Size(360, 740),
        escala: 2,
      );
      for (final titulo in ['mapa', 'juegos', 'premios', 'inicio']) {
        final boton = find.byKey(Key('nav_$titulo'));
        expect(boton.hitTestable(), findsOneWidget);
        await t.tap(boton);
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        await _recorrer(t);
      }
    },
  );

  testWidgets('Desplazar el mapa tras una pausa no selecciona una zona', (
    t,
  ) async {
    await _abrir(
      t,
      const MapaMagico(),
      tamano: const Size(390, 710),
      escala: 1,
    );
    final gesto = await t.startGesture(
      t.getCenter(find.byType(DosRiosAnimados)),
    );
    await t.pump(const Duration(milliseconds: 250));
    await gesto.moveBy(const Offset(0, -100));
    await gesto.up();
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(BarriosZonaPage), findsNothing);
    expect(find.byType(MapaMagico), findsOneWidget);
  });

  testWidgets('El mapa respeta la preferencia de reducir movimiento', (
    t,
  ) async {
    await t.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: DosRiosAnimados(),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
    expect(t.binding.transientCallbackCount, 0);
  });
}
