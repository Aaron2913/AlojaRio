/// Datos educativos locales para los 4 niveles de la pantalla 14 de Figma.
/// No sustituye las cinco preguntas originales de la trivia clásica.
class PreguntaNivel {
  const PreguntaNivel(this.texto, this.opciones, this.correcta, this.explicacion);
  final String texto;
  final List<String> opciones;
  final int correcta;
  final String explicacion;
}

abstract final class NivelesLocalDataSource {
  static const niveles = <List<PreguntaNivel>>[
    [
      PreguntaNivel('¿Por qué debemos cuidar las fuentes de agua?',
        ['¡Para proteger la vida!', 'Para cambiar el color', 'Para quitar los árboles'],
        0, '¡Proteges la vida del río!'),
      PreguntaNivel('¿Qué debemos hacer con una botella vacía?',
        ['Dejarla en el río', 'Llevarla al reciclaje', 'Arrojarla al suelo'],
        1, '¡Separar los residuos ayuda al agua!'),
      PreguntaNivel('¿Qué es una buena forma de ahorrar agua?',
        ['Dejar el grifo abierto', 'Usar agua sin parar', 'Cerrar el grifo al terminar'],
        2, '¡Cada gota cuenta!'),
    ],
    [
      PreguntaNivel('¿Qué animal puede vivir en el río?',
        ['Un pez', 'Un camello', 'Un pingüino en Loja'],
        0, '¡Los peces necesitan agua de buena calidad!'),
      PreguntaNivel('¿Qué ayudan a proteger las raíces?',
        ['Los residuos', 'El suelo', 'El ruido'], 1, '¡Los árboles cuidan el suelo!'),
      PreguntaNivel('¿Por qué no debemos dejar basura en el parque?',
        ['Mejora la vista', 'Protege la naturaleza', 'Ayuda a contaminar'],
        1, '¡Un entorno limpio protege la vida!'),
    ],
    [
      PreguntaNivel('¿Por qué los puentes son útiles en una ciudad?',
        ['Ayudan a cruzar cauces', 'Impiden caminar', 'Guardan residuos'],
        0, '¡Los puentes conectan lugares!'),
      PreguntaNivel('¿Cuál es el río de nuestra aventura?',
        ['Guayas', 'Malacatos', 'Amazonas'], 1, '¡Exploramos el río Malacatos de Loja!'),
      PreguntaNivel('¿Qué aprendemos al mirar fotos antiguas del río?',
        ['Cómo era antes el lugar', 'Cuántas gotitas tendremos', 'El clima de mañana'],
        0, '¡Comparar el pasado y el presente nos enseña!'),
    ],
    [
      PreguntaNivel('¿Cuál es la mejor decisión si encuentras basura?',
        ['Ignorarla', 'Recogerla con seguridad y desecharla correctamente', 'Arrojarla al agua'],
        1, '¡La responsabilidad comienza con buenas decisiones!'),
      PreguntaNivel('¿Qué debemos hacer con los animales del río?',
        ['Protegerlos', 'Molestarlos', 'Atrapar a todos'],
        0, '¡Observemos sin hacer daño!'),
      PreguntaNivel('¿Cómo podemos cuidar nuestro río?',
        ['Contaminarlo', 'Ahorrar agua y no dejar residuos', 'Quitar toda la vegetación'],
        1, '¡Cuidar el río es tarea de todos!'),
    ],
  ];
}
