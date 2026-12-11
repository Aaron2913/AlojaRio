import '../../domain/entities/pregunta.dart';

class PreguntaModel {
  const PreguntaModel(this.texto, this.opciones, this.correcta);
  final String texto;
  final List<String> opciones;
  final int correcta;
  Pregunta toEntity() =>
      Pregunta(texto: texto, opciones: opciones, indiceCorrecto: correcta);
}
