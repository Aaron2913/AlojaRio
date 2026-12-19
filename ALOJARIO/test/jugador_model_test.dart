import 'package:flutter_test/flutter_test.dart';
import 'package:alojario/features/jugador/domain/entities/jugador.dart';
import 'package:alojario/features/jugador/data/models/jugador_model.dart';

void main() {
  test('Modelo puede serializar saldo, inventario y progresos', () {
    const j = Jugador(
      nombre: 'Ana',
      personaje: 'Tuga',
      gotitas: 35,
      puntosLiga: 155,
      estrellas: 3,
      accesorioEquipado: 'gorro',
      accesorios: ['gorro'],
      recompensasCobradas: ['trivia_nivel_1'],
      retosCompletados: ['reto_album'],
    );
    final m = JugadorModel.fromEntity(j).toEntity();
    expect(m.nombre, 'Ana');
    expect(m.gotitas, 35);
    expect(m.puntosLiga, 155);
    expect(m.accesorioEquipado, 'gorro');
    expect(m.accesorios, contains('gorro'));
    expect(m.recompensasCobradas, contains('trivia_nivel_1'));
    expect(m.retosCompletados, contains('reto_album'));
  });
}
