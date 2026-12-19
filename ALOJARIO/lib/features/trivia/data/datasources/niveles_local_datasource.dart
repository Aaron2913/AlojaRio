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
        ['Cambia el clima', 'Hace ruido', 'Protege la vida'],
        2,
        'El agua es esencial para todos los seres vivos.',
      ),
      PreguntaNivel(
        '¿Qué haces con una botella vacía?',
        ['La dejo en el río', 'La reciclo', 'La entierro'],
        1,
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
        ['Aceite', 'Basura', 'Agua limpia'],
        2,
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
        ['Un camello', 'Un pez', 'Un león'],
        1,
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
        ['Al río', 'Al reciclaje', 'Al suelo'],
        1,
        'Puede convertirse en fibra nueva.',
      ),
      PreguntaNivel(
        '¿Qué río es emblemático de Loja?',
        ['Amazonas', 'Guayas', 'Malacatos'],
        2,
        'Exploramos el río Malacatos.',
      ),
      PreguntaNivel(
        '¿Por qué reciclar?',
        ['Produce basura', 'Ensucia', 'Recupera materiales'],
        2,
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
        ['Una bolsa', 'Zona drenada por ríos', 'Una montaña seca'],
        1,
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
        ['Basura', 'Contaminantes', 'Raíces'],
        2,
        'Las raíces sujetan el suelo de las orillas.',
      ),
      PreguntaNivel(
        '¿Qué residuos separas primero?',
        ['Por su tamaño', 'Por su material', 'Por su edad'],
        1,
        'El material determina el tratamiento adecuado.',
      ),
      PreguntaNivel(
        '¿Cómo ayuda un árbol al río?',
        ['Deja aceite', 'Quita oxígeno', 'Sombras y raíces'],
        2,
        'Reduce sedimentos y protege la ribera.',
      ),
      PreguntaNivel(
        '¿Qué contaminan aceites usados?',
        ['Solo el cielo', 'Suelo y agua', 'Nada'],
        1,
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
        ['Más basura', 'Mejor salud del río', 'Menos oxígeno'],
        1,
        'Una comunidad diversa suele indicar mejor ambiente.',
      ),
      PreguntaNivel(
        '¿Qué reduce microplásticos?',
        ['Quemarlos', 'Lanzarlos al río', 'Evitar plásticos innecesarios'],
        2,
        'Reducir su uso evita fragmentos persistentes.',
      ),
      PreguntaNivel(
        '¿Qué evalúa el monitoreo?',
        ['Solo colores', 'Cambios ambientales', 'Precios'],
        1,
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
        ['Usar una sola vez', 'Enterrar residuos', 'Reutilizar materiales'],
        2,
        'Busca mantener productos y materiales en uso.',
      ),
      PreguntaNivel(
        '¿Qué hace un corredor ecológico?',
        ['Aísla especies', 'Contamina', 'Conecta hábitats'],
        2,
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
        ['Origen desconocido', 'Fuente identificable', 'Ausencia total'],
        1,
        'Una descarga o tubería puede ser identificable.',
      ),
      PreguntaNivel(
        '¿Qué relación hay entre cauces y cuencas?',
        ['Son opuestos', 'No se relacionan', 'Cauces forman parte de cuencas'],
        2,
        'Las cuencas reúnen distintos cauces hacia una salida.',
      ),
      PreguntaNivel(
        '¿Qué evidencia calidad del agua?',
        ['Solo el tamaño', 'Indicadores biológicos y físicos', 'Solo el color'],
        1,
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
        ['Aumentar consumo', 'Priorizar prevención', 'Ocultar residuos'],
        1,
        'La prevención evita sustancias en el ambiente.',
      ),
      PreguntaNivel(
        '¿Qué permite la participación comunitaria?',
        ['Menos conocimiento', 'Daños mayores', 'Acciones sostenidas'],
        2,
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
          'Quemar, tirar, ocultar',
          'Comprar, desechar, repetir',
          'Reducir, reutilizar, reciclar',
        ],
        2,
        'Reducir genera el menor impacto.',
      ),
      PreguntaNivel(
        '¿Cómo protege el río el uso responsable?',
        ['Aumenta consumo', 'Reduce presión y residuos', 'Quita vegetación'],
        1,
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
