import '../../domain/entities/historia_zona.dart';
import '../../domain/repositories/historia_zona_repository.dart';

/// Contenido educativo adaptado del periódico de Loja (enero de 2026).
/// Es información pública/educativa fija. NO almacena perfiles de niños.
class HistoriaZonaRepositoryLocal implements HistoriaZonaRepository {
  const HistoriaZonaRepositoryLocal();

  @override
  HistoriaZona obtener(int id) => switch (id) {
    1 => const HistoriaZona(
      id: 1,
      nombre: 'Zona Sur',
      subtitulo: 'El Capulí y La Tebaida',
      escenas: [
        EscenaZona(
          emoji: '🌱',
          titulo: 'Un río entre huertos',
          texto:
              'Antes, en El Capulí, el río Malacatos acompañaba los huertos y cultivos. ¡El agua era parte de la vida del barrio!',
        ),
        EscenaZona(
          emoji: '🌳',
          titulo: 'El parque La Tebaida',
          texto:
              'La Tebaida tiene senderos y árboles junto al río. Cuando llueve muy fuerte, el agua puede cubrir sus partes más bajas.',
        ),
        EscenaZona(
          emoji: '🧹',
          titulo: '¡Hay una misión!',
          texto:
              'Los residuos y sedimentos pueden empeorar las crecidas. ¡Vamos a cuidar el parque y mantener limpio nuestro río!',
        ),
      ],
      pregunta: '¿La basura acumulada puede empeorar una inundación?',
      respuestaCorrecta: true,
      explicacion: '¡Sí! Los residuos pueden obstruir el paso del agua.',
    ),
    2 => const HistoriaZona(
      id: 2,
      nombre: 'Zona Centro',
      subtitulo: 'El León y la Puerta de la Ciudad',
      escenas: [
        EscenaZona(
          emoji: '🏙️',
          titulo: 'El río pasa por la ciudad',
          texto:
              'En El León, el Malacatos comparte espacio con casas, tiendas y calles. ¡El río también forma parte de Loja!',
        ),
        EscenaZona(
          emoji: '🌉',
          titulo: 'Los puentes necesitan ayuda',
          texto:
              'Cerca de la Puerta de la Ciudad, la basura y los troncos pueden atascarse en los puentes cuando hay crecidas.',
        ),
        EscenaZona(
          emoji: '💙',
          titulo: 'Podemos protegerlo',
          texto:
              'No arrojar basura y cuidar las orillas ayuda a que los ríos sigan siendo parte de una ciudad más limpia.',
        ),
      ],
      pregunta: '¿La basura atrapada bajo un puente ayuda a pasar el agua?',
      respuestaCorrecta: false,
      explicacion:
          '¡No! Puede bloquear el cauce y aumentar el riesgo de desbordamiento.',
    ),
    3 => const HistoriaZona(
      id: 3,
      nombre: 'Zona Norte',
      subtitulo: 'Jipiro, La Paz y Sauces Norte',
      escenas: [
        EscenaZona(
          emoji: '🦆',
          titulo: 'Jipiro está lleno de vida',
          texto:
              'En el Parque Jipiro hay aves, árboles y una laguna. Las crecidas pueden llevar residuos hasta estos espacios.',
        ),
        EscenaZona(
          emoji: '🌿',
          titulo: 'Árboles que cuidan',
          texto:
              'En La Paz, sauces, alisos y faiques ayudan a proteger las orillas y ofrecen refugio a los animales.',
        ),
        EscenaZona(
          emoji: '🏡',
          titulo: 'Sauces Norte también cuenta',
          texto:
              'Sauces Norte ha crecido mucho. Cuidar los residuos y el drenaje ayuda a proteger sus calles y su río durante las lluvias.',
        ),
      ],
      pregunta: '¿La vegetación ayuda a proteger las orillas del río?',
      respuestaCorrecta: true,
      explicacion: '¡Claro! Las raíces ayudan a sostener el suelo.',
    ),
    _ => throw ArgumentError.value(id, 'id', 'Zona no registrada'),
  };
}
