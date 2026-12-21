import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:alojario/features/sauces_norte/domain/entities/avance_sauces.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/minijuegos/domain/entities/tablero_sopa.dart';
import 'package:alojario/features/minijuegos/presentation/state/sopa_controller.dart';
import 'package:alojario/features/trivia/domain/reglas_trivia.dart';
import 'package:alojario/features/trivia/presentation/state/trivia_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final catalogo = CatalogoJuego.demo;

  test(
    'Sauces restaura hallazgos y solo avanza con la exploración y respuesta correctas',
    () {
      for (final mision in catalogo.sauces) {
        final meta = catalogo.metaSauces(mision.nivel);
        final avance = AvanceSauces(mision, meta);
        if (meta > 0) {
          avance.iniciarPreguntas();
          expect(avance.explorando, isTrue);
          expect(avance.avanzar(mision.preguntas.first.correcta), isFalse);
          for (var i = 0; i < meta; i++) {
            expect(avance.descubrir(i), isTrue);
          }
          if (mision.nivel == 5) {
            expect(avance.descubrir(0), isFalse);
            expect(avance.exploracionLista, isFalse);
            avance.descubrir(0);
          }
          avance.iniciarPreguntas();
        }
        final copia = AvanceSauces(mision, meta)..restaurar(avance.progreso);
        expect(copia.explorando, isFalse);
        expect(copia.hallazgos, avance.hallazgos);
        expect(copia.avanzar(-1), isFalse);
        expect(
          copia.avanzar(mision.preguntas.first.correcta),
          mision.preguntas.length > 1,
        );
        expect(
          () => copia.restaurar({
            ...avance.progreso,
            'hallazgos': [meta],
          }),
          throwsFormatException,
        );
      }
    },
  );

  test('Los récords de trivia corresponden al nivel y a sus preguntas', () {
    for (final (i, preguntas) in catalogo.trivia.indexed) {
      final id = 'trivia_nivel_${i + 1}';
      expect(ReglasTrivia.recordValido(id, 1), isFalse);
      expect(ReglasTrivia.recordValido(id, 2), isTrue);
      expect(ReglasTrivia.recordValido(id, preguntas.length), isTrue);
      expect(ReglasTrivia.recordValido(id, preguntas.length + 1), isFalse);
    }
    expect(ReglasTrivia.recordValido('trivia_nivel_01', 2), isFalse);
    expect(ReglasTrivia.recordValido('trivia_nivel_6', 2), isFalse);
  });

  test('Restaurar y reintentar la última respuesta no duplica los puntos', () {
    final preguntas = catalogo.trivia.first;
    final control = TriviaController(preguntas);
    addTearDown(control.dispose);
    final datos = {'respuestas': preguntas.map((p) => p.correcta).toList()};
    control.restaurar(datos, mantenerUltima: true);
    expect(control.actual, preguntas.last);
    expect(control.siguiente(mantenerUltima: true), isFalse);
    expect(control.progreso, datos);
    expect(control.puntaje, preguntas.length);
    expect(
      () => control.restaurar({
        'respuestas': [0, 99],
      }),
      throwsFormatException,
    );
    expect(control.progreso, datos);
    control.restaurar(datos);
    expect(control.terminado, isTrue);
    control.reiniciar();
    expect(control.puntaje, 0);
    expect(control.progreso['respuestas'], isEmpty);
  });

  test(
    'Tablero conserva el avance válido y rechaza rutas y partidas incompatibles',
    () {
      final nivel = catalogo.sopa.first;
      final tablero = TableroSopa(nivel);
      expect(tablero.tocar(-1), isFalse);
      expect(tablero.tocar(nivel.tamano * nivel.tamano), isFalse);
      tablero.tocar(0);
      tablero.tocar(1);
      expect(tablero.tocar(0), isTrue);
      expect(tablero.seleccion, [0]);
      tablero.cancelar();
      final palabra = nivel.objetivos.first;
      palabra.posiciones.forEach(tablero.tocar);
      expect(tablero.verificar(), palabra.texto);
      final avance = tablero.guardar();
      final otro = TableroSopa(nivel)..restaurar(avance);
      expect(otro.encontradas, tablero.encontradas);
      for (final datos in [
        {...avance, 'nivel': 2},
        {
          ...avance,
          'encontradas': ['OTRA'],
        },
        {
          ...avance,
          'encontradas': [palabra.texto, palabra.texto],
        },
      ]) {
        expect(() => otro.restaurar(datos), throwsFormatException);
        expect(otro.guardar(), avance);
      }
    },
  );

  testWidgets('El aviso de un intento fallido no borra la selección nueva', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final jugador = JugadorController(
      JugadorRepositoryImpl(JugadorMemoryDataSource()),
    );
    addTearDown(jugador.dispose);
    final control = SopaController(jugador, 1);
    addTearDown(control.dispose);
    control.tocar(0);
    expect(control.comprobar(), isFalse);
    expect(control.error, isTrue);
    control.tocar(1);
    control.tocar(2);
    await t.pump(const Duration(milliseconds: 600));
    expect(control.tablero.seleccion, [1, 2]);
    expect(control.error, isFalse);
  });
}
