import '../../domain/entities/mision_sauces.dart';

abstract final class MisionesSaucesLocalDataSource {
  static const niveles = <MisionSauces>[
    MisionSauces(
      nivel: 1,
      titulo: 'Detectives del barrio',
      descripcion: 'Reconoce residuos y espacios que debemos cuidar.',
      preguntas: [
        DesafioSauces(
          situacion: 'Encuentras una botella en el parque.',
          opciones: [
            'Dejarla allí',
            'Usar el recipiente adecuado',
            'Llevarla al desagüe',
          ],
          correcta: 1,
          explicacion:
              'Los residuos van en recipientes adecuados, nunca en desagües.',
        ),
        DesafioSauces(
          situacion: 'Ves un desagüe con tierra y residuos.',
          opciones: [
            'Entrar a limpiarlo',
            'Avisar a un adulto para reportarlo',
            'Jugar cerca',
          ],
          correcta: 1,
          explicacion:
              'El mantenimiento corresponde a adultos y personal capacitado.',
        ),
        DesafioSauces(
          situacion: '¿Qué ayuda a cuidar el suelo?',
          opciones: [
            'Árboles y áreas verdes',
            'Fundas en la calle',
            'Botellas en la acera',
          ],
          correcta: 0,
          explicacion:
              'La vegetación ayuda al entorno, pero no elimina por sí sola los riesgos.',
        ),
      ],
    ),
    MisionSauces(
      nivel: 2,
      titulo: 'El camino de la lluvia',
      descripcion: 'Observa cómo el agua baja y puede acumularse.',
      preguntas: [
        DesafioSauces(
          situacion:
              'Llueve en una calle alta. ¿Hacia dónde puede avanzar el agua?',
          opciones: [
            'Hacia sectores bajos',
            'Siempre hacia arriba',
            'Desaparece',
          ],
          correcta: 0,
          explicacion: 'La escorrentía puede descender hacia partes bajas.',
        ),
        DesafioSauces(
          situacion: 'Un desagüe está obstruido.',
          opciones: [
            'El drenaje puede ser más lento',
            'Nada cambia',
            'La lluvia se detiene',
          ],
          correcta: 0,
          explicacion:
              'Los residuos dificultan el drenaje, pero retirarlos no elimina todo riesgo.',
        ),
        DesafioSauces(
          situacion:
              '¿Acumulación urbana y desbordamiento del río son siempre lo mismo?',
          opciones: ['Sí', 'No, son fenómenos diferentes', 'Solo de noche'],
          correcta: 1,
          explicacion:
              'Puede haber acumulación por escorrentía o drenaje insuficiente sin desbordamiento.',
        ),
      ],
    ),
    MisionSauces(
      nivel: 3,
      titulo: 'Decisiones inteligentes',
      descripcion: 'Elige acciones seguras durante lluvias intensas.',
      preguntas: [
        DesafioSauces(
          situacion: 'Hay agua acumulada cerca de la parada.',
          opciones: [
            'Atravesarla',
            'Alejarse y pedir orientación adulta',
            'Acercarse al río',
          ],
          correcta: 1,
          explicacion: 'Nunca ingreses en agua de inundación.',
        ),
        DesafioSauces(
          situacion: 'El camino habitual está cubierto de agua.',
          opciones: [
            'Buscar una ruta segura con un adulto',
            'Correr por el agua',
            'Tocar cables',
          ],
          correcta: 0,
          explicacion: 'Mantén distancia y sigue indicaciones responsables.',
        ),
        DesafioSauces(
          situacion: 'Escuchas una indicación oficial.',
          opciones: [
            'Ignorarla',
            'Seguirla junto a un adulto',
            'Inventar otra alerta',
          ],
          correcta: 1,
          explicacion:
              'Las indicaciones oficiales ayudan a decidir con seguridad.',
        ),
      ],
    ),
    MisionSauces(
      nivel: 4,
      titulo: 'Guardianes comunicadores',
      descripcion: 'Relaciona problemas con acciones responsables.',
      preguntas: [
        DesafioSauces(
          situacion: 'SIMULACIÓN EDUCATIVA · Desagüe obstruido',
          opciones: [
            'Avisar a un adulto para reportarlo',
            'Entrar en él',
            'Callar',
          ],
          correcta: 0,
          explicacion: 'El reporte permite que personal capacitado lo revise.',
        ),
        DesafioSauces(
          situacion: 'SIMULACIÓN EDUCATIVA · Calle inundada',
          opciones: ['Mantenerse lejos', 'Cruzar nadando', 'Jugar'],
          correcta: 0,
          explicacion: 'El agua puede ocultar peligros.',
        ),
        DesafioSauces(
          situacion: 'SIMULACIÓN EDUCATIVA · Aviso oficial',
          opciones: [
            'Revisarlo con un adulto',
            'Crear rumores',
            'Acercarse al río',
          ],
          correcta: 0,
          explicacion: 'Consulta información oficial y evita rumores.',
        ),
      ],
    ),
    MisionSauces(
      nivel: 5,
      titulo: 'Sauces Norte preparado',
      descripcion: 'Combina todo lo aprendido.',
      preguntas: [
        DesafioSauces(
          situacion: 'Elige una acción preventiva con residuos.',
          opciones: [
            'Usar recipientes adecuados',
            'Tapar desagües',
            'Arrojarlos al río',
          ],
          correcta: 0,
          explicacion:
              'Gestionar bien los residuos mantiene limpios los espacios.',
        ),
        DesafioSauces(
          situacion: 'Ves agua acumulándose en una parte baja.',
          opciones: [
            'Mantener distancia y avisar',
            'Entrar a medirla',
            'Acercar personas',
          ],
          correcta: 0,
          explicacion: 'Reconoce el lugar sin exponerte y comunícalo.',
        ),
        DesafioSauces(
          situacion: 'Completa el tablero comunitario.',
          opciones: [
            'Informarse, prevenir y seguir indicaciones',
            'Improvisar alertas',
            'Ignorar avisos',
          ],
          correcta: 0,
          explicacion:
              'Prepararse combina prevención, comunicación y decisiones seguras.',
        ),
      ],
    ),
  ];
}
