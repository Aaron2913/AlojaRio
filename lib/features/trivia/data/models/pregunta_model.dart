import '../../domain/entities/pregunta.dart';

abstract final class PreguntaModel {
  static Pregunta desdeLista(List datos) => Pregunta(
    texto: datos[0] as String,
    opciones: List<String>.from(datos[1] as List),
    indiceCorrecto: datos[2] as int,
  );
}
