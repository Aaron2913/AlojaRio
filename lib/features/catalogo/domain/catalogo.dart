import 'package:flutter/material.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/explorar/domain/entities/barrio.dart';
import 'package:alojario/features/jugador/domain/entities/accesorio.dart';
import 'package:alojario/features/limpieza/domain/entities/residuo.dart';
import 'package:alojario/features/minijuegos/domain/entities/palabra_oculta.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';
import 'package:alojario/features/sauces_norte/domain/entities/mision_sauces.dart';
import 'package:alojario/features/trivia/domain/entities/pregunta.dart';
import 'package:alojario/features/trivia/domain/reglas_trivia.dart';
import 'package:alojario/features/minijuegos/domain/entities/palabra_crucigrama.dart';

class Catalogo {
  Catalogo({
    required this.revision,
    required this.accesorios,
    required Map<String, int> premios,
    this.hoy,
    required this.barrios,
    required this.clasica,
    required this.trivia,
    required this.sauces,
    required this.sopa,
    required this.pistas,
    required this.temas,
    required this.mitos,
    required this.crucigramas,
    required this.cartas,
    required this.clasifica,
    required this.residuos,
    required this.episodios,
    required this.descubre,
    required this.recoge,
    required this.album,
    required this.ayuda,
    required this.ayudaPregunta,
    required this.introSauces,
    required this.estacion1,
    required this.estacion2,
    required this.estacion5,
    required this.datoRio,
    required this.retoRio,
  }) : _premios = Map.unmodifiable(premios) {
    _validar();
  }

  final int revision;
  final PublicacionRio? hoy;
  final List<Accesorio> accesorios;
  final Map<String, int> _premios;
  int premio(String id) => _premios[id] ?? (throw AppException.catalogo);
  final List<Barrio> barrios;
  final List<Pregunta> clasica;
  final List<String> pistas, estacion2, estacion5;
  final List<List<PreguntaNivel>> trivia;
  final List<MisionSauces> sauces;
  final List<NivelSopaLetras> sopa;
  final List<(String, String, IconData)> temas;
  final List<List<(String, bool, String, IconData)>> mitos;
  final List<List<PalabraCrucigrama>> crucigramas;
  final List<(String, int, IconData)> cartas, clasifica;
  final List<Residuo> residuos;
  final List<(String, String, String)> episodios;
  final List<(String, IconData)> descubre, recoge;
  final List<(String, IconData, Color)> album;
  final List<(String, String, int)> ayuda;
  final (String, String, int) ayudaPregunta;
  final List<(IconData, String)> estacion1;
  final String introSauces, datoRio, retoRio;

  int metaSauces(int nivel) => switch (nivel) {
    1 => estacion1.length,
    2 => estacion2.length,
    5 => estacion5.length,
    _ => 0,
  };

  int limitePasos(String id) {
    switch (id) {
      case 'reto_descubre':
        return descubre.length;
      case 'reto_recoge':
        return recoge.length;
      case 'reto_album':
        return album.length;
      case 'viaje_pasado':
        return episodios.length - 1;
      default:
        final barrio = barrios
            .where((b) => 'historia_${b.id}' == id)
            .firstOrNull;
        if (barrio == null) throw AppException.perfilInvalido;
        return barrio.escenas.length - 1;
    }
  }

  void validarPasos(String id, List<int> pasos) {
    final limite = limitePasos(id);
    final lineal = id == 'viaje_pasado' || id.startsWith('historia_');
    for (final (i, n) in pasos.indexed) {
      if (n < 0 ||
          n >= limite ||
          (lineal && n != i) ||
          (i > 0 && n <= pasos[i - 1])) {
        throw AppException.perfilInvalido;
      }
    }
  }

  String get resumenMapa {
    if (barrios.isEmpty) return 'SIN BARRIOS PUBLICADOS';
    final rios = barrios.expand((b) => b.rios).toSet();
    final sectores = barrios.length == 1
        ? '1 BARRIO'
        : '${barrios.length} BARRIOS';
    return rios.isEmpty
        ? sectores
        : '$sectores · ${rios.length == 1 ? '1 RÍO' : '${rios.length} RÍOS'}';
  }

  void _validar() {
    void exigir(bool ok) {
      if (!ok) throw AppException.catalogo;
    }

    void pregunta(List<String> opciones, int correcta) {
      exigir(
        opciones.length >= 2 &&
            opciones.every((v) => v.trim().isNotEmpty) &&
            correcta >= 0 &&
            correcta < opciones.length,
      );
    }

    exigir(
      revision > 0 &&
          accesorios.map((a) => a.id).toSet().length == accesorios.length,
    );
    exigir(
      accesorios.every((a) => a.precio > 0 && CatalogoAccesorios.admite(a.id)),
    );
    exigir(_premios.values.every((n) => n >= 0 && n <= 100));
    premio(ProgressionNiveles.triviaClasica);
    for (final reto in RetoSector.values) {
      premio(reto.id);
    }
    for (final juego in JuegoNivel.values) {
      for (int n = 1; n <= ProgressionNiveles.maximo; n++) {
        premio(juego.actividad(n));
      }
    }
    exigir(barrios.map((b) => b.id).toSet().length == barrios.length);
    for (final b in barrios) {
      exigir(
        b.zonaId >= 1 &&
            b.zonaId <= 3 &&
            b.nombre.trim().isNotEmpty &&
            b.escenas.isNotEmpty &&
            RegExp(r'^[a-z0-9_]+$').hasMatch(b.id) &&
            const {
              'clasifica',
              'tebaida',
              'mito',
              'sopa',
              'memoria',
              'niveles',
            }.contains(b.juego),
      );
    }
    exigir(
      clasica.length == ReglasTrivia.clasica && pistas.length == clasica.length,
    );
    for (final p in clasica) {
      pregunta(p.opciones, p.correcta);
    }
    for (final serie in <List>[
      trivia,
      sauces,
      sopa,
      mitos,
      crucigramas,
      temas,
    ]) {
      exigir(serie.length == ProgressionNiveles.maximo);
    }
    for (final (i, nivel) in trivia.indexed) {
      exigir(
        nivel.length == ReglasTrivia.porNivel[i] &&
            sauces[i].nivel == i + 1 &&
            sauces[i].preguntas.isNotEmpty &&
            mitos[i].isNotEmpty &&
            crucigramas[i].isNotEmpty,
      );
      for (final p in nivel) {
        pregunta(p.opciones, p.correcta);
      }
      for (final p in sauces[i].preguntas) {
        pregunta(p.opciones, p.correcta);
      }
      for (final p in crucigramas[i]) {
        exigir(
          p.fila >= 0 &&
              p.columna >= 0 &&
              p.fila < 24 &&
              p.columna < 24 &&
              p.texto.length <= 24,
        );
      }
    }
    exigir(cartas.length == 24 && cartas.map((c) => c.$1).toSet().length == 24);
    for (final (i, c) in cartas.indexed) {
      exigir(c.$2 == i ~/ 2);
    }
    exigir(
      clasifica.length >= 15 && clasifica.every((c) => c.$2 >= 0 && c.$2 < 3),
    );
    exigir(
      residuos.where((r) => r.esBasura).length >= 18 &&
          residuos.map((r) => r.id).toSet().length == residuos.length,
    );
    exigir(
      episodios.isNotEmpty &&
          descubre.isNotEmpty &&
          descubre.map((v) => v.$1).toSet().length == descubre.length &&
          recoge.isNotEmpty &&
          recoge.map((v) => v.$1).toSet().length == recoge.length &&
          album.isNotEmpty &&
          album.map((v) => v.$1).toSet().length == album.length &&
          ayuda.map((v) => v.$3).toSet().length == ayuda.length &&
          ayuda.any((a) => a.$3 == ayudaPregunta.$3),
    );
    exigir(
      estacion1.isNotEmpty && estacion2.isNotEmpty && estacion5.isNotEmpty,
    );
  }
}

class PublicacionRio {
  const PublicacionRio(this.fecha, this.reto, this.clima);
  final String fecha;
  final String? reto, clima;
}
