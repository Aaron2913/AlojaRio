class PreguntaNivel {
  const PreguntaNivel(
    this.texto,
    this.opciones,
    this.correcta,
    this.explicacion,
  );
  final String texto;
  final List<String> opciones;
  final int correcta;
  final String explicacion;
}

abstract final class NivelesLocalDataSource {
  static const niveles = <List<PreguntaNivel>>[
    [
      PreguntaNivel(
        '¿Por qué cuidamos el agua?',
        ['Protege la vida', 'Cambia el clima', 'Hace ruido'],
        0,
        'El agua es esencial para todos los seres vivos.',
      ),
      PreguntaNivel(
        '¿Qué haces con una botella vacía?',
        ['La reciclo', 'La dejo en el río', 'La entierro'],
        0,
        'Separar residuos facilita su recuperación.',
      ),
      PreguntaNivel(
        '¿Cómo ahorrar al cepillarte?',
        ['Cierro el grifo', 'Lo dejo abierto', 'Uso un balde enorme'],
        0,
        'Cerrar el grifo evita desperdicio.',
      ),
      PreguntaNivel(
        '¿Qué necesitan los peces?',
        ['Agua limpia', 'Aceite', 'Basura'],
        0,
        'El agua limpia mantiene sano el hábitat.',
      ),
      PreguntaNivel(
        '¿Qué ayuda a las plantas?',
        ['El río limpio', 'El plástico', 'El humo'],
        0,
        'Las plantas dependen de agua y suelo sanos.',
      ),
    ],
    [
      PreguntaNivel(
        '¿Qué animal vive en el río?',
        ['Un pez', 'Un camello', 'Un león'],
        0,
        'Los peces respiran en el agua.',
      ),
      PreguntaNivel(
        '¿Qué hacen las raíces?',
        ['Protegen el suelo', 'Contaminan', 'Secan el río'],
        0,
        'Sujetan la tierra y reducen la erosión.',
      ),
      PreguntaNivel(
        '¿Dónde va el papel usado?',
        ['Al reciclaje', 'Al río', 'Al suelo'],
        0,
        'Puede convertirse en fibra nueva.',
      ),
      PreguntaNivel(
        '¿Qué río es emblemático de Loja?',
        ['Malacatos', 'Amazonas', 'Guayas'],
        0,
        'Exploramos el río Malacatos.',
      ),
      PreguntaNivel(
        '¿Por qué reciclar?',
        ['Recupera materiales', 'Produce basura', 'Ensucia'],
        0,
        'Reduce residuos y extracción de recursos.',
      ),
      PreguntaNivel(
        '¿Qué protege una ribera?',
        ['La vegetación', 'La basura', 'El humo'],
        0,
        'Filtra agua y conserva hábitat.',
      ),
    ],
    [
      PreguntaNivel(
        '¿Qué es una cuenca?',
        ['Zona drenada por ríos', 'Una bolsa', 'Una montaña seca'],
        0,
        'Incluye cauces que llevan agua al mismo lugar.',
      ),
      PreguntaNivel(
        '¿Qué significa biodiversidad?',
        ['Variedad de vida', 'Cantidad de basura', 'Número de casas'],
        0,
        'Incluye plantas, animales y ecosistemas.',
      ),
      PreguntaNivel(
        '¿Qué evita la erosión?',
        ['Raíces', 'Basura', 'Contaminantes'],
        0,
        'Las raíces sujetan el suelo de las orillas.',
      ),
      PreguntaNivel(
        '¿Qué residuos separas primero?',
        ['Por su material', 'Por su tamaño', 'Por su edad'],
        0,
        'El material determina el tratamiento adecuado.',
      ),
      PreguntaNivel(
        '¿Cómo ayuda un árbol al río?',
        ['Sombras y raíces', 'Deja aceite', 'Quita oxígeno'],
        0,
        'Reduce sedimentos y protege la ribera.',
      ),
      PreguntaNivel(
        '¿Qué contaminan aceites usados?',
        ['Suelo y agua', 'Solo el cielo', 'Nada'],
        0,
        'Deben llevarse a recepción especial.',
      ),
      PreguntaNivel(
        '¿Cómo prevenir contaminación?',
        ['Reducir y reciclar', 'Verter residuos', 'Quemar plástico'],
        0,
        'Prevenir es mejor que limpiar después.',
      ),
    ],
    [
      PreguntaNivel(
        '¿Qué es contaminación difusa?',
        ['Origen distribuido', 'Origen secreto', 'Agua limpia'],
        0,
        'Puede llegar desde calles, cultivos y suelos.',
      ),
      PreguntaNivel(
        '¿Qué indica variedad de peces?',
        ['Mejor salud del río', 'Más basura', 'Menos oxígeno'],
        0,
        'Una comunidad diversa suele indicar mejor ambiente.',
      ),
      PreguntaNivel(
        '¿Qué reduce microplásticos?',
        ['Evitar plásticos innecesarios', 'Quemarlos', 'Lanzarlos al río'],
        0,
        'Reducir su uso evita fragmentos persistentes.',
      ),
      PreguntaNivel(
        '¿Qué evalúa el monitoreo?',
        ['Cambios ambientales', 'Solo colores', 'Precios'],
        0,
        'Permite comprobar si las acciones funcionan.',
      ),
      PreguntaNivel(
        '¿Cómo restaurar una ribera?',
        ['Vegetación nativa', 'Quitar raíces', 'Cubrir con basura'],
        0,
        'La vegetación nativa protege suelo y hábitat.',
      ),
      PreguntaNivel(
        '¿Qué es economía circular?',
        ['Reutilizar materiales', 'Usar una sola vez', 'Enterrar residuos'],
        0,
        'Busca mantener productos y materiales en uso.',
      ),
      PreguntaNivel(
        '¿Qué hace un corredor ecológico?',
        ['Conecta hábitats', 'Aísla especies', 'Contamina'],
        0,
        'Permite movimientos y mantiene diversidad.',
      ),
      PreguntaNivel(
        '¿Qué debes hacer ante una fuga?',
        ['Reportarla y repararla', 'Ignorarla', 'Abrirla más'],
        0,
        'Las fugas desperdician agua y recursos.',
      ),
    ],
    [
      PreguntaNivel(
        '¿Qué diferencia contaminación puntual?',
        ['Fuente identificable', 'Origen desconocido', 'Ausencia total'],
        0,
        'Una descarga o tubería puede ser identificable.',
      ),
      PreguntaNivel(
        '¿Qué relación hay entre cauces y cuencas?',
        ['Cauces forman parte de cuencas', 'Son opuestos', 'No se relacionan'],
        0,
        'Las cuencas reúnen distintos cauces hacia una salida.',
      ),
      PreguntaNivel(
        '¿Qué evidencia calidad del agua?',
        ['Indicadores biológicos y físicos', 'Solo el tamaño', 'Solo el color'],
        0,
        'Se usan varios parámetros para evaluar salud.',
      ),
      PreguntaNivel(
        '¿Por qué conservar vegetación nativa?',
        ['Sostiene funciones ecológicas', 'Solo adorna', 'Impide el río'],
        0,
        'Está adaptada y mantiene relaciones locales.',
      ),
      PreguntaNivel(
        '¿Cómo reducir vertidos persistentes?',
        ['Priorizar prevención', 'Aumentar consumo', 'Ocultar residuos'],
        0,
        'La prevención evita sustancias en el ambiente.',
      ),
      PreguntaNivel(
        '¿Qué permite la participación comunitaria?',
        ['Acciones sostenidas', 'Menos conocimiento', 'Daños mayores'],
        0,
        'La comunidad vigila y cuida el territorio.',
      ),
      PreguntaNivel(
        '¿Qué mide una restauración exitosa?',
        ['Recuperación ecológica', 'Solo duración', 'Cantidad de cemento'],
        0,
        'Se comparan biodiversidad, suelo y calidad.',
      ),
      PreguntaNivel(
        '¿Qué estrategia jerarquiza residuos?',
        [
          'Reducir, reutilizar, reciclar',
          'Quemar, tirar, ocultar',
          'Comprar, desechar, repetir',
        ],
        0,
        'Reducir genera el menor impacto.',
      ),
      PreguntaNivel(
        '¿Cómo protege el río el uso responsable?',
        ['Reduce presión y residuos', 'Aumenta consumo', 'Quita vegetación'],
        0,
        'Disminuye extracción y contaminación.',
      ),
      PreguntaNivel(
        '¿Qué debe hacer un guardián ambiental?',
        ['Previene y aprende', 'Tira residuos', 'Contamina'],
        0,
        'Conoce, participa y aplica acciones responsables.',
      ),
    ],
  ];
}
