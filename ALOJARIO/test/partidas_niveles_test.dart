import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/minijuegos/data/datasources/sopa_letras_local_datasource.dart';
import 'package:alojario/features/minijuegos/presentation/pages/sopa_letras.dart';
import 'package:alojario/features/minijuegos/presentation/pages/mito_verdad.dart';
import 'package:alojario/features/minijuegos/presentation/pages/clasifica_residuos.dart';
import 'package:alojario/features/minijuegos/presentation/pages/crucigrama.dart';
import 'package:alojario/features/minijuegos/presentation/pages/memoria_parejas.dart';
import 'package:alojario/features/trivia/presentation/pages/trivia_niveles.dart';
import 'package:alojario/features/trivia/data/datasources/niveles_local_datasource.dart';
import 'package:alojario/features/sauces_norte/presentation/pages/guardianes_sauces_norte.dart';
import 'package:alojario/features/sauces_norte/data/datasources/misiones_sauces_local_datasource.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppDependencies.inicializar();
    await AppDependencies.jugadorController.seleccionar(
      nombre: 'Sol',
      personaje: 'Goti',
    );
  });
  // La mascota flota continuamente. Avanzamos el reloj de forma determinista.
  Future<void> animar(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(milliseconds: 850));
    await t.pump(const Duration(milliseconds: 600));
    await t.pump();
  }

  Future<void> mostrar(WidgetTester t, Finder item) async {
    if (item.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        item,
        260,
        scrollable: find.byType(Scrollable).first,
        maxScrolls: 12,
      );
    }
    await t.ensureVisible(item);
    await t.pump();
  }

  Future<void> abrir(WidgetTester t, Widget juego, {double ancho = 430}) async {
    await t.binding.setSurfaceSize(Size(ancho, 1800));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.pumpWidget(MaterialApp(home: juego));
    await animar(t);
  }

  Future<void> tocar(WidgetTester t, Finder item) async {
    await mostrar(t, item);
    await t.tap(item);
    await animar(t);
    expect(t.takeException(), isNull);
  }

  Future<void> avanzar(WidgetTester t, JuegoNivel juego, int nivel) async {
    final control = AppDependencies.jugadorController;
    expect(
      control.completo(juego.actividad(nivel)),
      isTrue,
      reason: '${juego.name} $nivel',
    );
    expect(
      control.gotitas,
      [
        for (int i = 1; i <= nivel; i++) juego.premio(i),
      ].reduce((a, b) => a + b),
    );
    expect(control.estrellas, nivel);
    final siguiente = find.text('SIGUIENTE NIVEL');
    if (nivel < 5) {
      await tocar(t, siguiente);
    } else {
      expect(siguiente, findsNothing);
      expect(find.text('Volver a jugar'), findsOneWidget);
    }
  }

  testWidgets(
    'Clasificación exige el recipiente correcto en los cinco niveles',
    (t) async {
      await abrir(t, const ClasificaResiduosPage(), ancho: 320);
      const tipos = [1, 0, 2, 1, 0, 2, 1, 0, 2, 1, 0, 2, 1, 1, 2];
      const cantidades = [6, 8, 10, 12, 15];
      await tocar(t, find.byKey(const Key('recipiente_2')));
      expect(find.textContaining('¡Casi!'), findsOneWidget);
      for (var n = 1; n <= 5; n++) {
        for (final tipo in tipos.take(cantidades[n - 1])) {
          await tocar(t, find.byKey(Key('recipiente_$tipo')));
          await t.pump(const Duration(milliseconds: 800));
          await animar(t);
        }
        await avanzar(t, JuegoNivel.clasificacion, n);
      }
    },
  );

  testWidgets('Memoria permite resolver las 40 parejas de los cinco tableros', (
    t,
  ) async {
    await abrir(t, const MemoriaParejasPage(), ancho: 320);
    const cartas = [
      "RÍO",
      "AGUA",
      "PEZ",
      "ALETAS",
      "ÁRBOL",
      "RAÍCES",
      "BASURA",
      "TACHO",
      "RANA",
      "HUMEDAL",
      "PLANTA",
      "OXÍGENO",
      "BOTELLA",
      "PLÁSTICO",
      "GOTA",
      "CAUCE",
      "AVE",
      "NIDO",
      "LIMPIO",
      "SIN BASURA",
      "BOSQUE",
      "SUELO",
      "RECICLA",
      "SEPARA",
    ];
    for (var n = 1; n <= 5; n++) {
      for (final carta in cartas.take(4 + 4 * n)) {
        await tocar(t, find.byKey(Key('memoria_$carta')));
      }
      await avanzar(t, JuegoNivel.memoria, n);
    }
  });

  testWidgets('Crucigrama acepta las 26 palabras, incluidas tildes y cruces', (
    t,
  ) async {
    await abrir(t, const CrucigramaPage(), ancho: 340);
    const niveles = [
      ["RÍO", "AGUA", "LOJA"],
      ["RÍO", "ÁRBOLES", "CONSERVA", "AGUA"],
      ["CUENCA", "RIBERA", "LOJA", "PECES", "OXIGENO"],
      ["BIODIVERSIDAD", "CUENCA", "CONTAMINA", "RECICLAJE", "RIBERA", "LOJA"],
      [
        "CONSERVACION",
        "BIODIVERSIDAD",
        "CONTAMINACION",
        "CUENCAS",
        "RIBERAS",
        "MALACATOS",
        "SOSTENIBLE",
        "RECICLAJE",
      ],
    ];
    for (var n = 1; n <= 5; n++) {
      for (final palabra in niveles[n - 1]) {
        final campo = find.byKey(const Key('entrada_crucigrama'));
        await mostrar(t, campo);
        await t.enterText(campo, palabra);
        await tocar(t, find.text('COMPROBAR ESTA PALABRA'));
      }
      await avanzar(t, JuegoNivel.crucigrama, n);
    }
  });

  testWidgets(
    'Mito o verdad espera la corrección y permite leer cada explicación',
    (t) async {
      await abrir(t, const MitoVerdadPage());
      const niveles = ["VMVMV", "VVMVMV", "VVMVVMV", "VVVMVMMV", "VVMVVVMVMV"];
      await tocar(t, find.text('NO, ES UN MITO'));
      await tocar(t, find.text('Intentar de nuevo'));
      expect(find.textContaining('PREGUNTA 1 DE'), findsOneWidget);
      for (var n = 1; n <= 5; n++) {
        for (final (i, tipo) in niveles[n - 1].split('').indexed) {
          await tocar(
            t,
            find.text(tipo == 'V' ? '¡SÍ, ES VERDAD!' : 'NO, ES UN MITO'),
          );
          await tocar(
            t,
            find.text(
              i == niveles[n - 1].length - 1
                  ? 'Completar nivel'
                  : 'Siguiente pregunta',
            ),
          );
        }
        await avanzar(t, JuegoNivel.mito, n);
      }
    },
  );

  testWidgets(
    'Trivia progresiva permite reintentar y superar los cinco niveles',
    (t) async {
      await abrir(t, const TriviaNivelPage(nivel: 1));
      for (var n = 0; n <= 5; n++) {
        final preguntas = NivelesLocalDataSource.niveles[n == 0 ? 0 : n - 1];
        expect(preguntas.map((p) => p.correcta).toSet(), {0, 1, 2});
        for (final (i, p) in preguntas.indexed) {
          final opcion = n == 0 ? (p.correcta + 1) % 3 : p.correcta;
          await tocar(t, find.byKey(Key('opcion_$opcion')));
          await tocar(
            t,
            find.text(
              i == preguntas.length - 1
                  ? 'VER MI RESULTADO'
                  : 'SIGUIENTE PREGUNTA',
            ),
          );
        }
        if (n == 0) {
          expect(AppDependencies.jugadorController.gotitas, 0);
          await tocar(t, find.text('VOLVER A INTENTAR'));
        } else {
          await avanzar(t, JuegoNivel.trivia, n);
        }
      }
    },
  );

  testWidgets(
    'Sauces Norte exige exploración y respuestas en las cinco estaciones',
    (t) async {
      final niveles = MisionesSaucesLocalDataSource.niveles;
      await abrir(t, NivelSaucesNortePage(mision: niveles.first));
      for (final m in niveles) {
        final n = m.nivel;
        if ({1, 2, 5}.contains(n)) {
          for (var i = 0; i < (n == 1 ? 6 : 3); i++) {
            await tocar(t, find.byKey(Key('hallazgo_$i')));
          }
          await tocar(t, find.text('CONTINUAR LA MISIÓN'));
        }
        for (final (i, p) in m.preguntas.indexed) {
          await tocar(t, find.byKey(Key('opcion_${p.correcta}')));
          await tocar(
            t,
            find.text(
              i == m.preguntas.length - 1
                  ? 'COMPLETAR ESTACIÓN'
                  : 'SIGUIENTE DESAFÍO',
            ),
          );
        }
        await avanzar(t, JuegoNivel.sauces, n);
      }
      expect(find.textContaining('MEDALLA DESBLOQUEADA'), findsOneWidget);
    },
  );

  testWidgets(
    'Las 23 palabras de la sopa se trazan y la práctica abre un tablero vacío',
    (t) async {
      await abrir(t, const SopaLetrasPage());
      for (final nivel in SopaLetrasLocalDataSource.niveles) {
        for (final palabra in nivel.objetivos) {
          final tablero = t.getRect(find.byKey(const Key('sopa_tablero')));
          final lado = tablero.width / nivel.tamano;
          for (final i in palabra.posiciones) {
            await t.tapAt(
              tablero.topLeft +
                  Offset(
                    (i % nivel.tamano + .5) * lado,
                    (i ~/ nivel.tamano + .5) * lado,
                  ),
            );
            await t.pump();
          }
          await tocar(t, find.text('COMPROBAR'));
          expect(find.text('✓ ${palabra.texto}'), findsOneWidget);
        }
        await avanzar(t, JuegoNivel.sopa, nivel.numero);
      }
      await tocar(t, find.text('Volver a jugar'));
      expect(find.text('0 / 6'), findsOneWidget);
      expect(AppDependencies.jugadorController.gotitas, 125);
    },
  );

  testWidgets('El selector bloquea niveles y restaura la partida tras salir', (
    t,
  ) async {
    await abrir(
      t,
      const Inicio(nombre: 'Sol', personaje: 'Goti', pestanaInicial: 2),
    );
    await tocar(t, find.byKey(const Key('elegir_Clasifica residuos')));
    final segundo = find.byKey(const Key('nivel_clasificacion_2'));
    expect(t.widget<ListTile>(segundo).enabled, isFalse);
    await tocar(t, find.byKey(const Key('nivel_clasificacion_1')));
    await tocar(t, find.byKey(const Key('recipiente_1')));
    await t.pump(const Duration(milliseconds: 900));
    await animar(t);
    await t.binding.handlePopRoute();
    await animar(t);
    await tocar(t, find.text('Salir'));
    await tocar(t, find.text('Clasifica residuos'));
    expect(find.text('2 DE 6'), findsOneWidget);
    expect(find.text('Retomamos tu partida.'), findsOneWidget);
    expect(AppDependencies.jugadorController.gotitas, 0);
  });

  testWidgets('La trivia clásica registra el resultado y no paga dos veces', (
    t,
  ) async {
    await abrir(
      t,
      const Inicio(nombre: 'Sol', personaje: 'Goti', pestanaInicial: 2),
    );
    final preguntas = AppDependencies.obtenerPreguntas();
    for (var vez = 0; vez < 2; vez++) {
      await tocar(t, find.text('Trivia clásica'));
      for (final (i, p) in preguntas.indexed) {
        await tocar(t, find.byKey(Key('opcion_${p.indiceCorrecto}')));
        await tocar(
          t,
          find.text(
            i == preguntas.length - 1
                ? 'VER MIS RESULTADOS'
                : 'SIGUIENTE PREGUNTA',
          ),
        );
      }
      await tocar(t, find.text('GUARDAR RESULTADO Y SALIR'));
      expect(AppDependencies.jugadorController.gotitas, 30);
      expect(AppDependencies.jugadorController.jugador!.mejorPuntaje, 5);
    }
  });

  testWidgets(
    'Una ruta directa al nivel bloqueado no deja entrar en el tablero',
    (t) async {
      await abrir(t, const MemoriaParejasPage(nivel: 5));
      expect(
        find.text('Completa primero los niveles anteriores.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('memoria_AGUA')), findsNothing);
      expect(AppDependencies.jugadorController.gotitas, 0);
    },
  );

  testWidgets(
    'La pareja y el orden de las cartas sobreviven a la recarga del perfil',
    (t) async {
      await abrir(t, const MemoriaParejasPage());
      final rio = find.byKey(const Key('memoria_RÍO'));
      final agua = find.byKey(const Key('memoria_AGUA'));
      // El aviso de recuperación desplaza la cuadrícula completa. Verificar
      // la posición de cada carta dentro de ella, incluida la pareja resuelta.
      List<Key?> orden() => t
          .widgetList<GestureDetector>(
            find.descendant(
              of: find.byType(GridView),
              matching: find.byWidgetPredicate(
                (w) =>
                    w is GestureDetector &&
                    w.key is ValueKey<String> &&
                    (w.key as ValueKey<String>).value.startsWith('memoria_'),
              ),
            ),
          )
          .map((carta) => carta.key)
          .toList();
      final inicial = orden();
      expect(inicial.toSet(), hasLength(8));
      await tocar(t, rio);
      await tocar(t, agua);
      await t.pumpWidget(const SizedBox.shrink());
      await AppDependencies.jugadorController.recargar();
      await t.pumpWidget(const MaterialApp(home: MemoriaParejasPage()));
      await animar(t);
      expect(find.text('Retomamos tu partida.'), findsOneWidget);
      expect(orden(), inicial);
      expect(find.text('RÍO'), findsOneWidget);
      expect(find.text('AGUA'), findsOneWidget);
      expect(find.textContaining('1 DE 4 PAREJAS'), findsOneWidget);
      expect(AppDependencies.jugadorController.gotitas, 0);
    },
  );
}
