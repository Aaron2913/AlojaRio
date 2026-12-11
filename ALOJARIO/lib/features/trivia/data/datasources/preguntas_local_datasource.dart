import '../models/pregunta_model.dart';

class PreguntasLocalDataSource {
  const PreguntasLocalDataSource();
  List<PreguntaModel> obtener() => const [
    PreguntaModel('¿Qué debemos hacer para cuidar el río?', [
      'Botar basura al agua',
      'Recoger los residuos',
      'Contaminar el río',
    ], 1),
    PreguntaModel('¿Qué debemos hacer al terminar de usar el agua?', [
      'Dejar el grifo abierto',
      'Cerrar el grifo',
      'Desperdiciar el agua',
    ], 1),
    PreguntaModel('¿Dónde debemos colocar la basura?', [
      'En el río',
      'En la calle',
      'En el basurero',
    ], 2),
    PreguntaModel('¿Por qué debemos cuidar los ríos?', [
      'Porque son importantes para la vida',
      'Porque podemos tirar basura',
      'Porque no sirven para nada',
    ], 0),
    PreguntaModel('¿Cómo podemos ahorrar agua en casa?', [
      'Dejar correr el agua',
      'Cerrar el grifo al cepillarnos',
      'Lavar con el grifo siempre abierto',
    ], 1),
  ];
}
