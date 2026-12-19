import '../../domain/entities/barrio.dart';
import '../../domain/repositories/barrio_repository.dart';

/// Relatos educativos adaptados del periódico urbanístico de Loja, enero 2026.
/// Las fotografías son recortes de sus páginas (consulte FUENTES_BARRIOS.md).
class BarrioRepositoryLocal implements BarrioRepository {
  const BarrioRepositoryLocal();
  static const barrios = <Barrio>[
    Barrio(
      id: 'capuli_ii',
      zonaId: 1,
      nombre: 'El Capulí II',
      rio: 'Malacatos',
      foto: 'assets/imagenes/barrios/capuli_ii.jpg',
      paginaFuente: 2,
      resumen: 'El barrio creció junto a huertos y al río.',
      escenas: [
        EscenaBarrio(
          '🌱',
          'Antes del gran crecimiento',
          'El Capulí era una zona de campos y huertos. El río acompañaba las tareas de muchas familias.',
        ),
        EscenaBarrio(
          '🏡',
          'Un barrio que cambió',
          'La ciudad fue creciendo cerca del río y los espacios naturales necesitaron más protección.',
        ),
        EscenaBarrio(
          '💙',
          'Nuestro reto',
          'Proteger las orillas y no arrojar basura ayuda a conservar el paisaje.',
        ),
      ],
      pregunta: '¿Los huertos del Capulí estuvieron relacionados con el río?',
      respuestaCorrecta: true,
      explicacion: '¡Sí! El agua acompañaba la vida rural del barrio.',
      juego: 'clasifica',
    ),
    Barrio(
      id: 'capuli_i',
      zonaId: 1,
      nombre: 'El Capulí I',
      rio: 'Malacatos',
      foto: 'assets/imagenes/barrios/capuli_i.jpg',
      paginaFuente: 6,
      resumen: 'Un río que necesita recuperar sus espacios naturales.',
      escenas: [
        EscenaBarrio(
          '🌳',
          'Recuerdos del río',
          'Antes, muchos vecinos disfrutaban de los espacios junto al Malacatos.',
        ),
        EscenaBarrio(
          '🧱',
          'El reto de hoy',
          'Los escombros y la basura han afectado algunas orillas y senderos.',
        ),
        EscenaBarrio(
          '🧹',
          'Una idea brillante',
          'Cuidar las áreas verdes y recoger residuos ayuda a recuperar el entorno.',
        ),
      ],
      pregunta: '¿Tirar escombros al río ayuda a protegerlo?',
      respuestaCorrecta: false,
      explicacion: 'No, los escombros afectan el cauce y el paisaje.',
      juego: 'clasifica',
    ),
    Barrio(
      id: 'tebaida',
      zonaId: 1,
      nombre: 'Parque La Tebaida',
      rio: 'Malacatos',
      foto: 'assets/imagenes/barrios/tebaida.jpg',
      paginaFuente: 10,
      resumen: 'Un parque de senderos y árboles que acompaña al río.',
      escenas: [
        EscenaBarrio(
          '🚲',
          'Un parque para compartir',
          'La Tebaida reúne caminos, canchas y zonas verdes para disfrutar en familia.',
        ),
        EscenaBarrio(
          '🌧️',
          'Cuando llueve mucho',
          'Los espacios más bajos pueden inundarse por el aumento del nivel del río.',
        ),
        EscenaBarrio(
          '🦆',
          '¡Cuidemos el parque!',
          'La basura y los sedimentos pueden afectar la vida alrededor del agua.',
        ),
      ],
      pregunta: '¿Los residuos pueden dificultar el paso del agua?',
      respuestaCorrecta: true,
      explicacion:
          '¡Exacto! Mantener el río limpio ayuda a proteger el parque.',
      juego: 'tebaida',
    ),
    Barrio(
      id: 'supermaxi',
      zonaId: 1,
      nombre: 'Sector Supermaxi',
      rio: 'Malacatos',
      foto: 'assets/imagenes/barrios/supermaxi.jpg',
      paginaFuente: 14,
      resumen: 'La ciudad creció a ambos lados del Malacatos.',
      escenas: [
        EscenaBarrio(
          '🏙️',
          'La ciudad cambia',
          'Con los años aparecieron más viviendas, comercios y calles cerca del cauce.',
        ),
        EscenaBarrio(
          '💦',
          'El río conserva memoria',
          'El agua sigue recorriendo Loja, aunque algunos tramos están entre muros.',
        ),
        EscenaBarrio(
          '🌿',
          'Un camino mejor',
          'Dejar espacio para la vegetación ayuda a cuidar las riberas.',
        ),
      ],
      pregunta: '¿El crecimiento de la ciudad cambió el entorno del río?',
      respuestaCorrecta: true,
      explicacion: 'Sí. Por eso es importante planificar y cuidar las orillas.',
      juego: 'mito',
    ),
    Barrio(
      id: 'el_leon',
      zonaId: 2,
      nombre: 'Sector El León',
      rio: 'Malacatos',
      foto: 'assets/imagenes/barrios/el_leon.jpg',
      paginaFuente: 19,
      resumen: 'Un barrio del centro donde el río convive con la ciudad.',
      escenas: [
        EscenaBarrio(
          '🚶',
          'Un barrio lleno de movimiento',
          'En El León hay viviendas, comercio y mucho tránsito cerca del río.',
        ),
        EscenaBarrio(
          '🌧️',
          'El desafío de las lluvias',
          'Cuando llueve fuerte, el río puede crecer y dificultar el paso por algunas calles.',
        ),
        EscenaBarrio(
          '🧹',
          'Tu misión',
          'Evitar que los residuos lleguen al cauce es una forma de ayudar.',
        ),
      ],
      pregunta: '¿La basura en el río puede complicar las crecidas?',
      respuestaCorrecta: true,
      explicacion: 'Sí. Los residuos pueden atascarse y obstruir el agua.',
      juego: 'mito',
    ),
    Barrio(
      id: 'puerta_ciudad',
      zonaId: 2,
      nombre: 'Puerta de la Ciudad',
      rio: 'Malacatos y Zamora',
      foto: 'assets/imagenes/barrios/puerta_ciudad.jpg',
      paginaFuente: 23,
      resumen: 'Cerca de este lugar se unen los ríos Malacatos y Zamora.',
      escenas: [
        EscenaBarrio(
          '🌉',
          'Dos ríos se encuentran',
          'El Malacatos y el Zamora se unen cerca de la Puerta de la Ciudad.',
        ),
        EscenaBarrio(
          '🛶',
          'Un encuentro importante',
          'Los puentes conectan barrios y ayudan a cruzar cerca de los ríos.',
        ),
        EscenaBarrio(
          '💙',
          'Ríos libres de basura',
          'Cuidar el cauce permite que el agua siga su camino sin obstrucciones.',
        ),
      ],
      pregunta:
          '¿El Malacatos y el Zamora se unen cerca de la Puerta de la Ciudad?',
      respuestaCorrecta: true,
      explicacion: '¡Sí! Allí los dos ríos continúan su recorrido juntos.',
      juego: 'mito',
    ),
    Barrio(
      id: 'mayorista',
      zonaId: 2,
      nombre: 'Sector Mayorista',
      rio: 'Zamora',
      foto: 'assets/imagenes/barrios/mayorista.jpg',
      paginaFuente: 27,
      resumen: 'Una zona comercial que cambió junto al río Zamora.',
      escenas: [
        EscenaBarrio(
          '🛒',
          'Un lugar de intercambio',
          'El sector Mayorista creció alrededor del mercado y de sus actividades comerciales.',
        ),
        EscenaBarrio(
          '🌊',
          'El río también importa',
          'El Zamora acompaña al barrio, pero algunas orillas perdieron vegetación.',
        ),
        EscenaBarrio(
          '🍃',
          'Una misión para todos',
          'Cuidar las áreas verdes y reducir los residuos beneficia a vecinos y comerciantes.',
        ),
      ],
      pregunta: '¿Las zonas comerciales también deben cuidar sus ríos?',
      respuestaCorrecta: true,
      explicacion: 'Por supuesto. Todas las personas podemos proteger el agua.',
      juego: 'clasifica',
    ),
    Barrio(
      id: 'jipiro',
      zonaId: 3,
      nombre: 'Parque Jipiro',
      rio: 'Zamora y afluentes',
      foto: 'assets/imagenes/barrios/jipiro.jpg',
      paginaFuente: 32,
      resumen: 'Un parque con laguna, aves y muchos espacios verdes.',
      escenas: [
        EscenaBarrio(
          '🦆',
          'Un hogar para las aves',
          'Jipiro cuenta con una laguna y lugares donde viven distintas aves.',
        ),
        EscenaBarrio(
          '🌧️',
          'La laguna necesita ayuda',
          'Después de las crecidas puede acumular residuos y sedimentos.',
        ),
        EscenaBarrio(
          '🌳',
          '¡Protejamos Jipiro!',
          'Los árboles y los espacios verdes son importantes para la vida del parque.',
        ),
      ],
      pregunta: '¿La laguna de Jipiro es importante para las aves?',
      respuestaCorrecta: true,
      explicacion: '¡Sí! Es parte de su hábitat y necesita protección.',
      juego: 'memoria',
    ),
    Barrio(
      id: 'la_paz',
      zonaId: 3,
      nombre: 'Barrio La Paz',
      rio: 'Zamora',
      foto: 'assets/imagenes/barrios/la_paz.jpg',
      paginaFuente: 36,
      resumen: 'Un corredor verde del Zamora que ha visto crecer la ciudad.',
      escenas: [
        EscenaBarrio(
          '🏘️',
          'De campos a ciudad',
          'La Paz y sus alrededores pasaron de tener más terrenos agrícolas a nuevos barrios.',
        ),
        EscenaBarrio(
          '🌿',
          'Árboles protectores',
          'Sauces, alisos y faiques ayudan a cuidar las riberas del río.',
        ),
        EscenaBarrio(
          '🐦',
          'Un sendero lleno de vida',
          'Las aves encuentran refugio entre la vegetación cercana al agua.',
        ),
      ],
      pregunta: '¿Los árboles de las orillas ayudan a proteger el suelo?',
      respuestaCorrecta: true,
      explicacion: '¡Claro! Sus raíces ayudan a mantener el terreno.',
      juego: 'sopa',
    ),
    Barrio(
      id: 'amable_maria',
      zonaId: 3,
      nombre: 'Amable María',
      rio: 'Zamora',
      foto: 'assets/imagenes/barrios/amable_maria.jpg',
      paginaFuente: 39,
      resumen: 'El río y las lluvias influyen en la vida del barrio.',
      escenas: [
        EscenaBarrio(
          '🏡',
          'Un barrio junto al río',
          'Amable María se desarrolló cerca del cauce del Zamora.',
        ),
        EscenaBarrio(
          '🌦️',
          'Agua de lluvia',
          'Las lluvias intensas y el drenaje insuficiente pueden afectar calles y caminos.',
        ),
        EscenaBarrio(
          '🌱',
          '¿Cómo ayudar?',
          'Cuidar las zonas verdes y no tapar desagües beneficia a todos.',
        ),
      ],
      pregunta: '¿Los desagües tapados pueden empeorar una inundación?',
      respuestaCorrecta: true,
      explicacion: 'Sí. El agua necesita caminos libres para circular.',
      juego: 'clasifica',
    ),
    Barrio(
      id: 'comil',
      zonaId: 3,
      nombre: 'Sector Comil 5',
      rio: 'Zamora',
      foto: 'assets/imagenes/barrios/comil.jpg',
      paginaFuente: 43,
      resumen: 'Un lugar donde el río guarda recuerdos de sus vecinos.',
      escenas: [
        EscenaBarrio(
          '🌾',
          'Historias de campo',
          'En los barrios cercanos al Comil había huertos y espacios campestres junto al río.',
        ),
        EscenaBarrio(
          '🏙️',
          'El barrio se transformó',
          'Con el crecimiento de la ciudad cambiaron las calles y las riberas.',
        ),
        EscenaBarrio(
          '💚',
          'Recuperar el verde',
          'Proteger los árboles ayuda a conservar la vida y los senderos.',
        ),
      ],
      pregunta: '¿Los árboles junto al río son parte de su ecosistema?',
      respuestaCorrecta: true,
      explicacion: '¡Sí! Dan refugio y ayudan a cuidar las riberas.',
      juego: 'mito',
    ),
    Barrio(
      id: 'sauces_i',
      zonaId: 3,
      nombre: 'Sauces Norte I',
      rio: 'Zamora',
      foto: 'assets/imagenes/barrios/sauces_i.jpg',
      paginaFuente: 47,
      resumen: 'Un barrio que creció entre calles, campos y el río.',
      escenas: [
        EscenaBarrio(
          '🛣️',
          'Un barrio en crecimiento',
          'Sauces Norte pasó de tener caminos sencillos a contar con más vías y viviendas.',
        ),
        EscenaBarrio(
          '💧',
          'Cuidar el agua de lluvia',
          'Las calles bajas pueden acumular agua si el drenaje no funciona correctamente.',
        ),
        EscenaBarrio(
          '🧹',
          'Nuestra aventura',
          'No arrojar plásticos ni llantas al río ayuda a proteger el barrio.',
        ),
      ],
      pregunta: '¿La basura arrojada al río puede perjudicar a los vecinos?',
      respuestaCorrecta: true,
      explicacion: 'Sí, contamina el agua y puede obstruir el cauce.',
      juego: 'sopa',
    ),
    Barrio(
      id: 'sauces_ii',
      zonaId: 3,
      nombre: 'Sauces Norte II',
      rio: 'Zamora',
      foto: 'assets/imagenes/barrios/sauces_ii.jpg',
      paginaFuente: 51,
      resumen: 'Un entorno donde conviven barrios y actividades agrícolas.',
      escenas: [
        EscenaBarrio(
          '🐄',
          'Entre barrio y campo',
          'En Sauces Norte II conviven viviendas y actividades relacionadas con el campo.',
        ),
        EscenaBarrio(
          '🌧️',
          'Atención a las lluvias',
          'Algunas calles y sectores han enfrentado problemas de lodo e inundaciones.',
        ),
        EscenaBarrio(
          '💙',
          'El río es de todos',
          'No arrojar basura ni aguas residuales al Zamora ayuda a la comunidad.',
        ),
      ],
      pregunta: '¿Cuidar los residuos ayuda a conservar el río Zamora?',
      respuestaCorrecta: true,
      explicacion: '¡Así es! Los residuos deben ir a lugares adecuados.',
      juego: 'memoria',
    ),
  ];
  @override
  List<Barrio> porZona(int zonaId) =>
      List.unmodifiable(barrios.where((b) => b.zonaId == zonaId));
  @override
  Barrio obtener(String id) => barrios.firstWhere((b) => b.id == id);
}
