import 'package:alojario/features/catalogo/data/catalogo_juego.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/jugador/data/datasources/jugador_memory_datasource.dart';
import 'package:alojario/features/jugador/data/repositories/jugador_repository_impl.dart';
import 'package:alojario/features/jugador/domain/usecases/guardar_jugador.dart';
import 'package:alojario/features/jugador/domain/usecases/registrar_resultado.dart';
import 'package:alojario/features/premios/domain/usecases/evaluar_medallas.dart';
import 'package:alojario/features/limpieza/presentation/state/limpieza_controller.dart';
import 'package:alojario/features/trivia/data/datasources/preguntas_local_datasource.dart';
import 'package:alojario/features/trivia/data/repositories/preguntas_repository_impl.dart';
import 'package:alojario/features/trivia/domain/usecases/obtener_preguntas.dart';

void main() {
  test('Conserva la mejor trivia aunque la nueva sea menor', () async {
    final repo = JugadorRepositoryImpl(JugadorMemoryDataSource());
    await GuardarJugador(repo)(nombre: '  Alex  ', personaje: 'Goti');
    await RegistrarResultado(repo).trivia(5);
    await RegistrarResultado(repo).trivia(2);
    expect(repo.obtener()!.nombre, 'Alex');
    expect(repo.obtener()!.ultimoPuntaje, 2);
    expect(repo.obtener()!.mejorPuntaje, 5);
    final medallas = EvaluarMedallas()(
      mejorPuntaje: repo.obtener()!.mejorPuntaje,
      misionCompletada: false,
    );
    expect(medallas[2].desbloqueada, isTrue);
  });

  test('La misión recoge cada residuo una sola vez', () {
    final ctrl = LimpiezaController(disponibles: CatalogoJuego.demo.residuos);
    expect(ctrl.recoger('botella'), isTrue);
    expect(ctrl.recoger('botella'), isFalse);
    expect(ctrl.recoger('funda'), isTrue);
    expect(ctrl.recoger('lata'), isTrue);
    expect(ctrl.terminado, isTrue);
    expect(ctrl.puntos, 3);
    ctrl.dispose();
  });

  test('Trivia conserva cinco preguntas y respuestas válidas', () {
    final preguntas = ObtenerPreguntas(
      PreguntasRepositoryImpl(PreguntasLocalDataSource()),
    )();
    expect(preguntas.length, 5);
    for (final pregunta in preguntas) {
      expect(
        pregunta.indiceCorrecto,
        inInclusiveRange(0, pregunta.opciones.length - 1),
      );
    }
  });
}
