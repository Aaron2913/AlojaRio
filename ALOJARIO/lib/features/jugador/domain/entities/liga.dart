import 'package:alojario/core/error/app_exception.dart';

/// Una posición por puntaje distinto. Los empates comparten puesto.
class Liga {
  Liga._(this.puntos, this.puesto, this.podio);
  final int puntos;
  final int? puesto;
  final List<int> podio;

  factory Liga.desdeServidor(Map<String, dynamic> respuesta) {
    if (respuesta case {
      'points': final int puntos,
      'rank': final int? puesto,
      'podium': final List valores,
    }) {
      if (puntos < 0 ||
          valores.length > 3 ||
          (puesto == null) != (puntos == 0)) {
        throw AppException.liga;
      }
      final podio = <int>[];
      for (final valor in valores) {
        if (valor is! int ||
            valor <= 0 ||
            (podio.isNotEmpty && valor >= podio.last)) {
          throw AppException.liga;
        }
        podio.add(valor);
      }
      if (puesto != null &&
          (puesto < 1 ||
              (puesto <= 3
                  ? puesto > podio.length || podio[puesto - 1] != puntos
                  : podio.length != 3 || puntos >= podio.last))) {
        throw AppException.liga;
      }
      return Liga._(puntos, puesto, List.unmodifiable(podio));
    }
    throw AppException.liga;
  }
}
