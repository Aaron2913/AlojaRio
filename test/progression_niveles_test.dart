import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';

void main() {
  test('un usuario nuevo comienza en el nivel uno', () {
    expect(ProgressionNiveles.siguienteNivel(<String>{}, 'crucigrama'), 1);
  });

  test('avanza secuencialmente solo con niveles confirmados', () {
    expect(
      ProgressionNiveles.siguienteNivel({'crucigrama_nivel_1'}, 'crucigrama'),
      2,
    );
  });

  test('después del nivel cinco permite repetir el último', () {
    final completados = {for (int i = 1; i <= 5; i++) 'memoria_nivel_$i'};
    expect(ProgressionNiveles.siguienteNivel(completados, 'memoria'), 5);
  });

  test('las recompensas siguen una escala de 10 a 30', () {
    expect(
      [for (int i = 1; i <= 5; i++) ProgressionNiveles.reward(i)],
      [10, 15, 20, 25, 30],
    );
  });
}
