import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/minijuegos/domain/usecases/reglas_desbloqueo_nivel.dart';

void main() {
  const reglas = ReglasDesbloqueoNivel();

  test(
    'Una partida histórica permite repetir sin saltar los niveles anteriores',
    () {
      for (final juego in JuegoNivel.values) {
        final historial = {juego.actividad(2)};
        expect(juego.disponible(1, historial), isTrue);
        expect(juego.disponible(2, historial), isTrue);
        expect(juego.disponible(3, historial), isFalse);
        historial.add(juego.actividad(1));
        expect(juego.disponible(3, historial), isTrue);
        expect(() => juego.disponible(6, historial), throwsRangeError);
      }
    },
  );

  test('el primer nivel siempre está disponible', () {
    expect(
      reglas.estaDesbloqueado(
        nivel: 1,
        prefijoActividad: 'sopa_letras',
        estaCompletada: (_) => false,
      ),
      isTrue,
    );
  });

  test('completar nivel 1 desbloquea nivel 2 pero no nivel 3', () {
    final completadas = {'sopa_letras_nivel_1'};
    bool completo(String id) => completadas.contains(id);

    expect(
      reglas.estaDesbloqueado(
        nivel: 2,
        prefijoActividad: 'sopa_letras',
        estaCompletada: completo,
      ),
      isTrue,
    );
    expect(
      reglas.estaDesbloqueado(
        nivel: 3,
        prefijoActividad: 'sopa_letras',
        estaCompletada: completo,
      ),
      isFalse,
    );
  });

  test('el progreso de otro juego no desbloquea la sopa', () {
    final completadas = {'trivia_nivel_1'};
    expect(
      reglas.estaDesbloqueado(
        nivel: 2,
        prefijoActividad: 'sopa_letras',
        estaCompletada: completadas.contains,
      ),
      isFalse,
    );
  });
}
