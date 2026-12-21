import 'dart:convert';
import 'dart:io';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';

Map<String, dynamic> catalogoDePrueba() => {
  'revision': 1,
  'accessories': [
    {'id': 'sombrero', 'name': 'Sombrero', 'price': 65},
  ],
  'rewards': {
    for (final juego in JuegoNivel.values)
      for (int n = 1; n <= 5; n++) juego.actividad(n): juego.premio(n),
    for (final reto in RetoSector.values) reto.id: reto.premio,
    'trivia_agua': 30,
  },
  'content': jsonDecode(
    File(
      'supabase/migrations/202612190001_catalogo_y_liga.sql',
    ).readAsStringSync().split(r'$contenido$')[1],
  ),
};
