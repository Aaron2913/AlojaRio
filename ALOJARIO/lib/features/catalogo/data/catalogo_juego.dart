import 'package:flutter/material.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/explorar/data/repositories/barrio_repository_local.dart';
import 'package:alojario/features/jugador/domain/entities/accesorio.dart';
import 'package:alojario/features/limpieza/domain/entities/residuo.dart';
import 'package:alojario/features/minijuegos/data/datasources/sopa_letras_local_datasource.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';
import 'package:alojario/features/sauces_norte/data/datasources/misiones_sauces_local_datasource.dart';
import 'package:alojario/features/trivia/data/datasources/niveles_local_datasource.dart';
import 'package:alojario/features/trivia/data/datasources/preguntas_local_datasource.dart';
import 'contenido_demo.dart';
import 'package:alojario/features/minijuegos/domain/entities/palabra_crucigrama.dart';
import '../domain/catalogo.dart';
import 'package:alojario/core/formatos/fecha.dart';

/// Traduce la edición publicada o la demostración al mismo modelo de dominio.
abstract final class CatalogoJuego {
  static Catalogo _leer(
    int revision,
    List<Accesorio> accesorios,
    Map<String, int> premios,
    Map<String, dynamic> datos, {
    PublicacionRio? hoy,
    bool local = false,
  }) {
    final pregunta = datos['ayudaPregunta'] as List;
    return Catalogo(
      revision: revision,
      accesorios: accesorios,
      premios: premios,
      hoy: hoy,
      barrios: BarrioRepositoryLocal.leerBarrios(
        datos['barrios'] as List,
        demo: local,
      ),
      clasica: PreguntasLocalDataSource.construir(datos['clasica'] as List),
      trivia: NivelesLocalDataSource.construir(datos['trivia'] as List),
      sauces: MisionesSaucesLocalDataSource.construir(datos['sauces'] as List),
      sopa: SopaLetrasLocalDataSource.construir(datos['sopa'] as List),
      pistas: List<String>.from(datos['pistas'] as List),
      temas: [
        for (final p in datos['temas'] as List)
          (_texto(p[0]), _texto(p[1]), _icono(p[2])),
      ],
      mitos: [
        for (final nivel in datos['mito'] as List)
          [
            for (final p in nivel as List)
              (_texto(p[0]), p[1] as bool, _texto(p[2]), _icono(p[3])),
          ],
      ],
      crucigramas: [
        for (final nivel in datos['crucigrama'] as List)
          [
            for (final p in nivel as List)
              PalabraCrucigrama(
                _texto(p[0]),
                _texto(p[1]),
                p[2] as int,
                p[3] as int,
                p[4] as bool,
                Color(p[5] as int),
              ),
          ],
      ],
      cartas: [
        for (final p in datos['memoria'] as List)
          (_texto(p[0]), p[1] as int, _icono(p[2])),
      ],
      clasifica: [
        for (final p in datos['clasifica'] as List)
          (_texto(p[0]), p[1] as int, _icono(p[2])),
      ],
      residuos: [
        for (final p in datos['limpieza'] as List)
          Residuo(_texto(p[0]), _texto(p[1]), esBasura: p[2] as bool),
      ],
      episodios: [
        for (final p in datos['viaje'] as List)
          (_texto(p[0]), _texto(p[1]), _texto(p[2])),
      ],
      descubre: [
        for (final p in datos['descubre'] as List) (_texto(p[0]), _icono(p[1])),
      ],
      recoge: [
        for (final p in datos['recoge'] as List) (_texto(p[0]), _icono(p[1])),
      ],
      album: [
        for (final p in datos['album'] as List)
          (_texto(p[0]), _icono(p[1]), Color(p[2] as int)),
      ],
      ayuda: [
        for (final p in datos['ayuda'] as List)
          (_texto(p[0]), _texto(p[1]), p[2] as int),
      ],
      ayudaPregunta: (
        _texto(pregunta[0]),
        _texto(pregunta[1]),
        pregunta[2] as int,
      ),
      introSauces: _texto(datos['introSauces']),
      estacion1: [
        for (final p in datos['estacion1'] as List)
          (_icono(p[0]), _texto(p[1])),
      ],
      estacion2: List<String>.from(datos['estacion2'] as List),
      estacion5: List<String>.from(datos['estacion5'] as List),
      datoRio: _texto(datos['rio']['dato']),
      retoRio: _texto(datos['rio']['reto']),
    );
  }

  static Catalogo desdeServidor(Map<String, dynamic> respuesta) {
    if (respuesta.containsKey('content') && respuesta['content'] == null) {
      throw AppException.sinContenido;
    }
    try {
      final premios = Map<String, int>.from(respuesta['rewards'] as Map);
      final tienda = [
        for (final a in respuesta['accessories'] as List)
          Accesorio(_texto(a['id']), _texto(a['name']), a['price'] as int),
      ];
      return _leer(
        respuesta['revision'] as int,
        tienda,
        premios,
        respuesta['content'] as Map<String, dynamic>,
        hoy: respuesta['today'] == null
            ? null
            : _leerRio(respuesta['today'] as Map<String, dynamic>),
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw AppException.catalogo;
    }
  }

  static final demo = _leer(
    1,
    CatalogoAccesorios.accesorios,
    {
      for (final juego in JuegoNivel.values)
        for (int n = 1; n <= ProgressionNiveles.maximo; n++)
          juego.actividad(n): juego.premio(n),
      ProgressionNiveles.triviaClasica: ProgressionNiveles.premioTriviaClasica,
      for (final reto in RetoSector.values) reto.id: reto.premio,
    },
    leerEdicionDemo(),
    local: true,
  );
}

String _texto(dynamic valor) {
  if (valor is! String || valor.trim().isEmpty) throw AppException.catalogo;
  return valor;
}

PublicacionRio _leerRio(Map<String, dynamic> datos) {
  final dia = _texto(datos['day']);
  final fecha = fechaDeLoja(dia);
  final reto = datos['challenge'] == null ? null : _texto(datos['challenge']);
  final tiempo = datos['weather'] as Map<String, dynamic>?;
  String? clima;
  if (tiempo != null) {
    final temperatura = tiempo['temperature'] as num;
    final hora = _texto(tiempo['time']);
    if (!temperatura.isFinite ||
        temperatura < -90 ||
        temperatura > 60 ||
        !RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(hora)) {
      throw AppException.catalogo;
    }
    clima = '$temperatura °C · $hora · ${_texto(tiempo["source"])}';
  }
  return PublicacionRio(fecha, reto, clima);
}

// Solo se admiten iconos incluidos en la aplicación.
IconData _icono(dynamic nombre) =>
    _iconos[nombre] ?? (throw AppException.catalogo);
const _iconos = {
  'air': Icons.air,
  'analytics': Icons.analytics,
  'architecture': Icons.architecture,
  'build': Icons.build,
  'calendar_today_rounded': Icons.calendar_today_rounded,
  'category': Icons.category,
  'circle': Icons.circle,
  'clean_hands': Icons.clean_hands,
  'cleaning_services': Icons.cleaning_services,
  'delete': Icons.delete,
  'delete_outline': Icons.delete_outline,
  'description_outlined': Icons.description_outlined,
  'eco': Icons.eco,
  'emoji_events': Icons.emoji_events,
  'flutter_dash': Icons.flutter_dash,
  'forest': Icons.forest,
  'grass': Icons.grass,
  'grass_outlined': Icons.grass_outlined,
  'groups': Icons.groups,
  'history_edu': Icons.history_edu,
  'home': Icons.home,
  'inventory': Icons.inventory,
  'inventory_2': Icons.inventory_2,
  'landscape': Icons.landscape,
  'local_drink': Icons.local_drink,
  'local_drink_outlined': Icons.local_drink_outlined,
  'loop': Icons.loop,
  'mail': Icons.mail,
  'map': Icons.map,
  'newspaper': Icons.newspaper,
  'park': Icons.park,
  'park_outlined': Icons.park_outlined,
  'park_rounded': Icons.park_rounded,
  'pest_control': Icons.pest_control,
  'pets': Icons.pets,
  'place': Icons.place,
  'recycling': Icons.recycling,
  'recycling_rounded': Icons.recycling_rounded,
  'school': Icons.school,
  'science': Icons.science,
  'set_meal': Icons.set_meal,
  'set_meal_outlined': Icons.set_meal_outlined,
  'set_meal_rounded': Icons.set_meal_rounded,
  'shopping_bag': Icons.shopping_bag,
  'shopping_bag_outlined': Icons.shopping_bag_outlined,
  'takeout_dining': Icons.takeout_dining,
  'takeout_dining_outlined': Icons.takeout_dining_outlined,
  'warning': Icons.warning,
  'water': Icons.water,
  'water_drop': Icons.water_drop,
  'water_drop_outlined': Icons.water_drop_outlined,
  'water_outlined': Icons.water_outlined,
  'waves': Icons.waves,
  'workspace_premium': Icons.workspace_premium,
};
