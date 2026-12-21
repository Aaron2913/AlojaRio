-- Fase 2. Aplicar una vez después de 202612180001 en una base de prueba.
begin;

create table alojario_private.accessories (
  id text primary key check (id in ('sombrero','gorro','corona','mochila')),
  name text not null check (char_length(btrim(name)) between 1 and 32),
  price integer not null check (price > 0),
  position smallint not null unique
);
insert into alojario_private.accessories (id,name,price,position) values
  ('sombrero','Sombrero',65,1), ('gorro','Gorro de héroe',80,2),
  ('corona','Corona',90,3), ('mochila','Mochila',120,4);

-- Cada publicación completa conserva su versión. Los datos iniciales provienen
-- de los juegos y las historias de AlojaRio. No hay perfiles de ejemplo.
create table alojario_private.education (
  revision integer primary key check (revision > 0),
  content jsonb not null check (jsonb_typeof(content) = 'object'),
  published_at timestamptz not null default now()
);
revoke all on alojario_private.accessories, alojario_private.education
  from public, anon, authenticated;
insert into alojario_private.education(revision,content) values (1,$contenido$
{
  "barrios": [
    {"id":"capuli_ii","zonaId":1,"nombre":"El Capulí II","rio":"Malacatos","foto":"assets/imagenes/barrios/capuli_ii.jpg","paginaFuente":2,"resumen":"El barrio creció junto a huertos y al río.","escenas":[["🌱","Antes del gran crecimiento","El Capulí era una zona de campos y huertos. El río acompañaba las tareas de muchas familias."],["🏡","Un barrio que cambió","La ciudad fue creciendo cerca del río y los espacios naturales necesitaron más protección."],["💙","Nuestro reto","Proteger las orillas y no arrojar basura ayuda a conservar el paisaje."]],"pregunta":"¿Los huertos del Capulí estuvieron relacionados con el río?","respuestaCorrecta":true,"explicacion":"¡Sí! El agua acompañaba la vida rural del barrio.","juego":"clasifica"},
    {"id":"capuli_i","zonaId":1,"nombre":"El Capulí I","rio":"Malacatos","foto":"assets/imagenes/barrios/capuli_i.jpg","paginaFuente":6,"resumen":"Un río que necesita recuperar sus espacios naturales.","escenas":[["🌳","Recuerdos del río","Antes, muchos vecinos disfrutaban de los espacios junto al Malacatos."],["🧱","El reto de hoy","Los escombros y la basura han afectado algunas orillas y senderos."],["🧹","Una idea brillante","Cuidar las áreas verdes y recoger residuos ayuda a recuperar el entorno."]],"pregunta":"¿Tirar escombros al río ayuda a protegerlo?","respuestaCorrecta":false,"explicacion":"No, los escombros afectan el cauce y el paisaje.","juego":"clasifica"},
    {"id":"tebaida","zonaId":1,"nombre":"Parque La Tebaida","rio":"Malacatos","foto":"assets/imagenes/barrios/tebaida.jpg","paginaFuente":10,"resumen":"Un parque de senderos y árboles que acompaña al río.","escenas":[["🚲","Un parque para compartir","La Tebaida reúne caminos, canchas y zonas verdes para disfrutar en familia."],["🌧️","Cuando llueve mucho","Los espacios más bajos pueden inundarse por el aumento del nivel del río."],["🦆","¡Cuidemos el parque!","La basura y los sedimentos pueden afectar la vida alrededor del agua."]],"pregunta":"¿Los residuos pueden dificultar el paso del agua?","respuestaCorrecta":true,"explicacion":"¡Exacto! Mantener el río limpio ayuda a proteger el parque.","juego":"tebaida"},
    {"id":"supermaxi","zonaId":1,"nombre":"Sector Supermaxi","rio":"Malacatos","foto":"assets/imagenes/barrios/supermaxi.jpg","paginaFuente":14,"resumen":"La ciudad creció a ambos lados del Malacatos.","escenas":[["🏙️","La ciudad cambia","Con los años aparecieron más viviendas, comercios y calles cerca del cauce."],["💦","El río conserva memoria","El agua sigue recorriendo Loja, aunque algunos tramos están entre muros."],["🌿","Un camino mejor","Dejar espacio para la vegetación ayuda a cuidar las riberas."]],"pregunta":"¿El crecimiento de la ciudad cambió el entorno del río?","respuestaCorrecta":true,"explicacion":"Sí. Por eso es importante planificar y cuidar las orillas.","juego":"mito"},
    {"id":"el_leon","zonaId":2,"nombre":"Sector El León","rio":"Malacatos","foto":"assets/imagenes/barrios/el_leon.jpg","paginaFuente":19,"resumen":"Un barrio del centro donde el río convive con la ciudad.","escenas":[["🚶","Un barrio lleno de movimiento","En El León hay viviendas, comercio y mucho tránsito cerca del río."],["🌧️","El desafío de las lluvias","Cuando llueve fuerte, el río puede crecer y dificultar el paso por algunas calles."],["🧹","Tu misión","Evitar que los residuos lleguen al cauce es una forma de ayudar."]],"pregunta":"¿La basura en el río puede complicar las crecidas?","respuestaCorrecta":true,"explicacion":"Sí. Los residuos pueden atascarse y obstruir el agua.","juego":"mito"},
    {"id":"puerta_ciudad","zonaId":2,"nombre":"Puerta de la Ciudad","rio":"Malacatos y Zamora","foto":"assets/imagenes/barrios/puerta_ciudad.jpg","paginaFuente":23,"resumen":"Cerca de este lugar se unen los ríos Malacatos y Zamora.","escenas":[["🌉","Dos ríos se encuentran","El Malacatos y el Zamora se unen cerca de la Puerta de la Ciudad."],["🛶","Un encuentro importante","Los puentes conectan barrios y ayudan a cruzar cerca de los ríos."],["💙","Ríos libres de basura","Cuidar el cauce permite que el agua siga su camino sin obstrucciones."]],"pregunta":"¿El Malacatos y el Zamora se unen cerca de la Puerta de la Ciudad?","respuestaCorrecta":true,"explicacion":"¡Sí! Allí los dos ríos continúan su recorrido juntos.","juego":"mito"},
    {"id":"mayorista","zonaId":2,"nombre":"Sector Mayorista","rio":"Zamora","foto":"assets/imagenes/barrios/mayorista.jpg","paginaFuente":27,"resumen":"Una zona comercial que cambió junto al río Zamora.","escenas":[["🛒","Un lugar de intercambio","El sector Mayorista creció alrededor del mercado y de sus actividades comerciales."],["🌊","El río también importa","El Zamora acompaña al barrio, pero algunas orillas perdieron vegetación."],["🍃","Una misión para todos","Cuidar las áreas verdes y reducir los residuos beneficia a vecinos y comerciantes."]],"pregunta":"¿Las zonas comerciales también deben cuidar sus ríos?","respuestaCorrecta":true,"explicacion":"Por supuesto. Todas las personas podemos proteger el agua.","juego":"clasifica"},
    {"id":"jipiro","zonaId":3,"nombre":"Parque Jipiro","rio":"Zamora y afluentes","foto":"assets/imagenes/barrios/jipiro.jpg","paginaFuente":32,"resumen":"Un parque con laguna, aves y muchos espacios verdes.","escenas":[["🦆","Un hogar para las aves","Jipiro cuenta con una laguna y lugares donde viven distintas aves."],["🌧️","La laguna necesita ayuda","Después de las crecidas puede acumular residuos y sedimentos."],["🌳","¡Protejamos Jipiro!","Los árboles y los espacios verdes son importantes para la vida del parque."]],"pregunta":"¿La laguna de Jipiro es importante para las aves?","respuestaCorrecta":true,"explicacion":"¡Sí! Es parte de su hábitat y necesita protección.","juego":"memoria"},
    {"id":"la_paz","zonaId":3,"nombre":"Barrio La Paz","rio":"Zamora","foto":"assets/imagenes/barrios/la_paz.jpg","paginaFuente":36,"resumen":"Un corredor verde del Zamora que ha visto crecer la ciudad.","escenas":[["🏘️","De campos a ciudad","La Paz y sus alrededores pasaron de tener más terrenos agrícolas a nuevos barrios."],["🌿","Árboles protectores","Sauces, alisos y faiques ayudan a cuidar las riberas del río."],["🐦","Un sendero lleno de vida","Las aves encuentran refugio entre la vegetación cercana al agua."]],"pregunta":"¿Los árboles de las orillas ayudan a proteger el suelo?","respuestaCorrecta":true,"explicacion":"¡Claro! Sus raíces ayudan a mantener el terreno.","juego":"sopa"},
    {"id":"amable_maria","zonaId":3,"nombre":"Amable María","rio":"Zamora","foto":"assets/imagenes/barrios/amable_maria.jpg","paginaFuente":39,"resumen":"El río y las lluvias influyen en la vida del barrio.","escenas":[["🏡","Un barrio junto al río","Amable María se desarrolló cerca del cauce del Zamora."],["🌦️","Agua de lluvia","Las lluvias intensas y el drenaje insuficiente pueden afectar calles y caminos."],["🌱","¿Cómo ayudar?","Cuidar las zonas verdes y no tapar desagües beneficia a todos."]],"pregunta":"¿Los desagües tapados pueden empeorar una inundación?","respuestaCorrecta":true,"explicacion":"Sí. El agua necesita caminos libres para circular.","juego":"clasifica"},
    {"id":"comil","zonaId":3,"nombre":"Sector Comil 5","rio":"Zamora","foto":"assets/imagenes/barrios/comil.jpg","paginaFuente":43,"resumen":"Un lugar donde el río guarda recuerdos de sus vecinos.","escenas":[["🌾","Historias de campo","En los barrios cercanos al Comil había huertos y espacios campestres junto al río."],["🏙️","El barrio se transformó","Con el crecimiento de la ciudad cambiaron las calles y las riberas."],["💚","Recuperar el verde","Proteger los árboles ayuda a conservar la vida y los senderos."]],"pregunta":"¿Los árboles junto al río son parte de su ecosistema?","respuestaCorrecta":true,"explicacion":"¡Sí! Dan refugio y ayudan a cuidar las riberas.","juego":"mito"},
    {"id":"sauces_i","zonaId":3,"nombre":"Sauces Norte I","rio":"Zamora","foto":"assets/imagenes/barrios/sauces_i.jpg","paginaFuente":47,"resumen":"Un barrio que creció entre calles, campos y el río.","escenas":[["🛣️","Un barrio en crecimiento","Sauces Norte pasó de tener caminos sencillos a contar con más vías y viviendas."],["💧","Cuidar el agua de lluvia","Las calles bajas pueden acumular agua si el drenaje no funciona correctamente."],["🧹","Nuestra aventura","No arrojar plásticos ni llantas al río ayuda a proteger el barrio."]],"pregunta":"¿La basura arrojada al río puede perjudicar a los vecinos?","respuestaCorrecta":true,"explicacion":"Sí, contamina el agua y puede obstruir el cauce.","juego":"sopa"},
    {"id":"sauces_ii","zonaId":3,"nombre":"Sauces Norte II","rio":"Zamora","foto":"assets/imagenes/barrios/sauces_ii.jpg","paginaFuente":51,"resumen":"Un entorno donde conviven barrios y actividades agrícolas.","escenas":[["🐄","Entre barrio y campo","En Sauces Norte II conviven viviendas y actividades relacionadas con el campo."],["🌧️","Atención a las lluvias","Algunas calles y sectores han enfrentado problemas de lodo e inundaciones."],["💙","El río es de todos","No arrojar basura ni aguas residuales al Zamora ayuda a la comunidad."]],"pregunta":"¿Cuidar los residuos ayuda a conservar el río Zamora?","respuestaCorrecta":true,"explicacion":"¡Así es! Los residuos deben ir a lugares adecuados.","juego":"memoria"}
  ],
  "clasica": [
    ["¿Qué debemos hacer para cuidar el río?",["Botar basura al agua","Recoger los residuos","Contaminar el río"],1],
    ["¿Qué debemos hacer al terminar de usar el agua?",["Dejar el grifo abierto","Cerrar el grifo","Desperdiciar el agua"],1],
    ["¿Dónde debemos colocar la basura?",["En el río","En la calle","En el basurero"],2],
    ["¿Por qué debemos cuidar los ríos?",["Porque son importantes para la vida","Porque podemos tirar basura","Porque no sirven para nada"],0],
    ["¿Cómo podemos ahorrar agua en casa?",["Dejar correr el agua","Cerrar el grifo al cepillarnos","Lavar con el grifo siempre abierto"],1]
  ],
  "pistas": [
    "Piensa en una acción que quite la contaminación, no que la aumente.",
    "¿Cómo evitas que el agua siga saliendo cuando no la usas?",
    "Busca el lugar adecuado para depositar residuos.",
    "Recuerda que muchas plantas y animales necesitan los ríos.",
    "Cuando te cepillas, ¿necesitas el grifo abierto todo el tiempo?"
  ],
  "trivia": [
    [["¿Por qué cuidamos el agua?",["Cambia el clima","Hace ruido","Protege la vida"],2,"El agua es esencial para todos los seres vivos."],["¿Qué haces con una botella vacía?",["La dejo en el río","La reciclo","La entierro"],1,"Separar residuos facilita su recuperación."],["¿Cómo ahorrar al cepillarte?",["Cierro el grifo","Lo dejo abierto","Uso un balde enorme"],0,"Cerrar el grifo evita desperdicio."],["¿Qué necesitan los peces?",["Aceite","Basura","Agua limpia"],2,"El agua limpia mantiene sano el hábitat."],["¿Qué ayuda a las plantas?",["El río limpio","El plástico","El humo"],0,"Las plantas dependen de agua y suelo sanos."]],
    [["¿Qué animal vive en el río?",["Un camello","Un pez","Un león"],1,"Los peces respiran en el agua."],["¿Qué hacen las raíces?",["Protegen el suelo","Contaminan","Secan el río"],0,"Sujetan la tierra y reducen la erosión."],["¿Dónde va el papel usado?",["Al río","Al reciclaje","Al suelo"],1,"Puede convertirse en fibra nueva."],["¿Qué río es emblemático de Loja?",["Amazonas","Guayas","Malacatos"],2,"Exploramos el río Malacatos."],["¿Por qué reciclar?",["Produce basura","Ensucia","Recupera materiales"],2,"Reduce residuos y extracción de recursos."],["¿Qué protege una ribera?",["La vegetación","La basura","El humo"],0,"Filtra agua y conserva hábitat."]],
    [["¿Qué es una cuenca?",["Una bolsa","Zona drenada por ríos","Una montaña seca"],1,"Incluye cauces que llevan agua al mismo lugar."],["¿Qué significa biodiversidad?",["Variedad de vida","Cantidad de basura","Número de casas"],0,"Incluye plantas, animales y ecosistemas."],["¿Qué evita la erosión?",["Basura","Contaminantes","Raíces"],2,"Las raíces sujetan el suelo de las orillas."],["¿Qué residuos separas primero?",["Por su tamaño","Por su material","Por su edad"],1,"El material determina el tratamiento adecuado."],["¿Cómo ayuda un árbol al río?",["Deja aceite","Quita oxígeno","Sombras y raíces"],2,"Reduce sedimentos y protege la ribera."],["¿Qué contaminan aceites usados?",["Solo el cielo","Suelo y agua","Nada"],1,"Deben llevarse a recepción especial."],["¿Cómo prevenir contaminación?",["Reducir y reciclar","Verter residuos","Quemar plástico"],0,"Prevenir es mejor que limpiar después."]],
    [["¿Qué es contaminación difusa?",["Origen distribuido","Origen secreto","Agua limpia"],0,"Puede llegar desde calles, cultivos y suelos."],["¿Qué indica variedad de peces?",["Más basura","Mejor salud del río","Menos oxígeno"],1,"Una comunidad diversa suele indicar mejor ambiente."],["¿Qué reduce microplásticos?",["Quemarlos","Lanzarlos al río","Evitar plásticos innecesarios"],2,"Reducir su uso evita fragmentos persistentes."],["¿Qué evalúa el monitoreo?",["Solo colores","Cambios ambientales","Precios"],1,"Permite comprobar si las acciones funcionan."],["¿Cómo restaurar una ribera?",["Vegetación nativa","Quitar raíces","Cubrir con basura"],0,"La vegetación nativa protege suelo y hábitat."],["¿Qué es economía circular?",["Usar una sola vez","Enterrar residuos","Reutilizar materiales"],2,"Busca mantener productos y materiales en uso."],["¿Qué hace un corredor ecológico?",["Aísla especies","Contamina","Conecta hábitats"],2,"Permite movimientos y mantiene diversidad."],["¿Qué debes hacer ante una fuga?",["Reportarla y repararla","Ignorarla","Abrirla más"],0,"Las fugas desperdician agua y recursos."]],
    [["¿Qué diferencia contaminación puntual?",["Origen desconocido","Fuente identificable","Ausencia total"],1,"Una descarga o tubería puede ser identificable."],["¿Qué relación hay entre cauces y cuencas?",["Son opuestos","No se relacionan","Cauces forman parte de cuencas"],2,"Las cuencas reúnen distintos cauces hacia una salida."],["¿Qué evidencia calidad del agua?",["Solo el tamaño","Indicadores biológicos y físicos","Solo el color"],1,"Se usan varios parámetros para evaluar salud."],["¿Por qué conservar vegetación nativa?",["Sostiene funciones ecológicas","Solo adorna","Impide el río"],0,"Está adaptada y mantiene relaciones locales."],["¿Cómo reducir vertidos persistentes?",["Aumentar consumo","Priorizar prevención","Ocultar residuos"],1,"La prevención evita sustancias en el ambiente."],["¿Qué permite la participación comunitaria?",["Menos conocimiento","Daños mayores","Acciones sostenidas"],2,"La comunidad vigila y cuida el territorio."],["¿Qué mide una restauración exitosa?",["Recuperación ecológica","Solo duración","Cantidad de cemento"],0,"Se comparan biodiversidad, suelo y calidad."],["¿Qué estrategia jerarquiza residuos?",["Quemar, tirar, ocultar","Comprar, desechar, repetir","Reducir, reutilizar, reciclar"],2,"Reducir genera el menor impacto."],["¿Cómo protege el río el uso responsable?",["Aumenta consumo","Reduce presión y residuos","Quita vegetación"],1,"Disminuye extracción y contaminación."],["¿Qué debe hacer un guardián ambiental?",["Previene y aprende","Tira residuos","Contamina"],0,"Conoce, participa y aplica acciones responsables."]]
  ],
  "sauces": [
    {"nivel":1,"titulo":"Detectives del barrio","descripcion":"Reconoce residuos y espacios que debemos cuidar.","preguntas":[{"situacion":"Encuentras una botella en el parque.","opciones":["Dejarla allí","Usar el recipiente adecuado","Llevarla al desagüe"],"correcta":1,"explicacion":"Los residuos van en recipientes adecuados, nunca en desagües."},{"situacion":"Ves un desagüe con tierra y residuos.","opciones":["Entrar a limpiarlo","Avisar a un adulto para reportarlo","Jugar cerca"],"correcta":1,"explicacion":"El mantenimiento corresponde a adultos y personal capacitado."},{"situacion":"¿Qué ayuda a cuidar el suelo?","opciones":["Árboles y áreas verdes","Fundas en la calle","Botellas en la acera"],"correcta":0,"explicacion":"La vegetación ayuda al entorno, pero no elimina por sí sola los riesgos."}]},
    {"nivel":2,"titulo":"El camino de la lluvia","descripcion":"Observa cómo el agua baja y puede acumularse.","preguntas":[{"situacion":"Llueve en una calle alta. ¿Hacia dónde puede avanzar el agua?","opciones":["Hacia sectores bajos","Siempre hacia arriba","Desaparece"],"correcta":0,"explicacion":"La escorrentía puede descender hacia partes bajas."},{"situacion":"Un desagüe está obstruido.","opciones":["El drenaje puede ser más lento","Nada cambia","La lluvia se detiene"],"correcta":0,"explicacion":"Los residuos dificultan el drenaje, pero retirarlos no elimina todo riesgo."},{"situacion":"¿Acumulación urbana y desbordamiento del río son siempre lo mismo?","opciones":["Sí","No, son fenómenos diferentes","Solo de noche"],"correcta":1,"explicacion":"Puede haber acumulación por escorrentía o drenaje insuficiente sin desbordamiento."}]},
    {"nivel":3,"titulo":"Decisiones inteligentes","descripcion":"Elige acciones seguras durante lluvias intensas.","preguntas":[{"situacion":"Hay agua acumulada cerca de la parada.","opciones":["Atravesarla","Alejarse y pedir orientación adulta","Acercarse al río"],"correcta":1,"explicacion":"Nunca ingreses en agua de inundación."},{"situacion":"El camino habitual está cubierto de agua.","opciones":["Buscar una ruta segura con un adulto","Correr por el agua","Tocar cables"],"correcta":0,"explicacion":"Mantén distancia y sigue indicaciones responsables."},{"situacion":"Escuchas una indicación oficial.","opciones":["Ignorarla","Seguirla junto a un adulto","Inventar otra alerta"],"correcta":1,"explicacion":"Las indicaciones oficiales ayudan a decidir con seguridad."}]},
    {"nivel":4,"titulo":"Guardianes comunicadores","descripcion":"Relaciona problemas con acciones responsables.","preguntas":[{"situacion":"SIMULACIÓN EDUCATIVA · Desagüe obstruido","opciones":["Avisar a un adulto para reportarlo","Entrar en él","Callar"],"correcta":0,"explicacion":"El reporte permite que personal capacitado lo revise."},{"situacion":"SIMULACIÓN EDUCATIVA · Calle inundada","opciones":["Mantenerse lejos","Cruzar nadando","Jugar"],"correcta":0,"explicacion":"El agua puede ocultar peligros."},{"situacion":"SIMULACIÓN EDUCATIVA · Aviso oficial","opciones":["Revisarlo con un adulto","Crear rumores","Acercarse al río"],"correcta":0,"explicacion":"Consulta información oficial y evita rumores."}]},
    {"nivel":5,"titulo":"Sauces Norte preparado","descripcion":"Combina todo lo aprendido.","preguntas":[{"situacion":"Elige una acción preventiva con residuos.","opciones":["Usar recipientes adecuados","Tapar desagües","Arrojarlos al río"],"correcta":0,"explicacion":"Gestionar bien los residuos mantiene limpios los espacios."},{"situacion":"Ves agua acumulándose en una parte baja.","opciones":["Mantener distancia y avisar","Entrar a medirla","Acercar personas"],"correcta":0,"explicacion":"Reconoce el lugar sin exponerte y comunícalo."},{"situacion":"Completa el tablero comunitario.","opciones":["Informarse, prevenir y seguir indicaciones","Improvisar alertas","Ignorar avisos"],"correcta":0,"explicacion":"Prepararse combina prevención, comunicación y decisiones seguras."}]}
  ],
  "sopa": [
    [1,5,"Palabras cortas horizontales",[["AGUA",0,0,0,1],["LOJA",2,1,0,1],["RÍO",4,2,0,1]]],
    [2,7,"Horizontales y verticales",[["GOTI",0,0,0,1],["TUGA",2,1,0,1],["COLI",0,6,1,0],["AGUA",3,4,1,0]]],
    [3,9,"También aparecen diagonales",[["ZAMORA",0,0,0,1],["RÍO",1,8,1,0],["FAUNA",2,0,1,1],["FLORA",8,1,-1,1],["LIMPIO",3,7,0,-1]]],
    [4,10,"Palabras largas y direcciones inversas",[["MALACATOS",0,9,0,-1],["RECICLAR",9,0,-1,0],["RESIDUOS",9,9,-1,-1],["CUIDAR",2,1,1,1],["BOSQUE",1,9,0,-1]]],
    [5,12,"Todas las direcciones",[["BIODIVERSO",0,0,0,1],["CONTAMINAR",11,11,0,-1],["NATURALEZA",1,0,1,1],["CONSERVAR",10,0,-1,1],["ECOSISTEMA",0,11,1,0],["VIDA",1,10,1,-1]]]
  ],
  "crucigrama": [
    [["RIO","1. Por aquí corre el agua",1,1,true,4287750133],["AGUA","2. Líquido que da vida",3,0,true,4294958990],["LOJA","3. Nuestra ciudad",0,3,false,4290375627]],
    [["RIO","1. Cauce que da vida",0,1,false,4287750133],["ARBOLES","2. Protegen las orillas",0,0,true,4290375627],["CONSERVA","3. Acción de cuidar",2,0,true,4294958990],["AGUA","4. Recurso esencial",2,7,false,4291685118]],
    [["CUENCA","1. Zona que recoge agua",0,5,false,4287750133],["RIBERA","2. Borde del río",2,2,false,4290375627],["LOJA","3. Ciudad de los ríos",2,0,false,4294958990],["PECES","4. Animales acuáticos",0,3,true,4291685118],["OXIGENO","5. Lo producen las plantas",3,0,true,4292266239]],
    [["BIODIVERSIDAD","1. Variedad de seres vivos",2,0,true,4287750133],["CUENCA","2. Territorio drenado por ríos",0,6,false,4290375627],["CONTAMINA","3. Introduce sustancias dañinas",5,2,true,4294958990],["RECICLAJE","4. Recupera materiales",0,4,true,4291685118],["RIBERA","5. Orilla protegida",0,0,false,4292266239],["LOJA","6. Provincia ecuatoriana",4,3,false,4294824898]],
    [["CONSERVACION","1. Acción de proteger la naturaleza",1,1,false,4287750133],["BIODIVERSIDAD","2. Vida diversa en un ecosistema",10,0,true,4290375627],["CONTAMINACION","3. Presencia de agentes dañinos",0,9,false,4294958990],["CUENCAS","4. Conjunto de ríos y quebradas",0,5,true,4291685118],["RIBERAS","5. Tierras junto al cauce",0,3,false,4292266239],["MALACATOS","6. Río emblemático de Loja",8,4,true,4294824898],["SOSTENIBLE","7. Satisfacción responsable del presente",6,3,true,4291163870],["RECICLAJE","8. Nuevo uso de materiales",4,3,true,4294960287]]
  ],
  "mito": [
    [["¿Los árboles ayudan a cuidar el río?",true,"Sus raíces mantienen el suelo firme y ayudan a proteger la ribera.","park_rounded"],["¿Es bueno arrojar botellas al agua?",false,"Las botellas contaminan y pueden hacer daño a los animales.","water_drop_outlined"],["¿Los peces necesitan agua limpia?",true,"El agua limpia permite que los seres vivos estén más sanos.","set_meal_rounded"],["¿El río se cuida solamente una vez al año?",false,"¡Lo cuidamos todos los días con pequeñas acciones!","calendar_today_rounded"],["¿Separar los residuos ayuda al ambiente?",true,"¡Sí! Separarlos facilita su recuperación y reciclaje.","recycling_rounded"]],
    [["¿Los árboles protegen las orillas?",true,"Sus raíces mantienen el suelo.","park"],["¿Cerrar el grifo ahorra agua?",true,"Sí, cada acción evita desperdicio.","water_drop"],["¿La basura mejora el río?",false,"Contamina el agua y daña animales.","delete"],["¿Reciclar una botella ayuda?",true,"Permite crear nuevos objetos.","recycling"],["¿Los peces viven bien con aceite?",false,"Los aceites impiden respirar mejor.","set_meal"],["¿Plantamos sin dañar el suelo?",true,"Protegemos vegetación y hábitat.","eco"]],
    [["¿Una cuenca recoge varios cauces?",true,"Drena el agua hacia ríos principales.","waves"],["¿El Malacatos forma parte de Loja?",true,"Es un río importante de nuestra provincia.","map"],["¿Toda basura puede ir al mismo tacho?",false,"La separación facilita el reciclaje.","recycling"],["¿La biodiversidad incluye plantas y animales?",true,"Incluye genes, especies y ecosistemas.","pets"],["¿Las raíces pueden evitar erosión?",true,"Sujetan el suelo de las riberas.","grass"],["¿Contaminar es cuidar el río?",false,"Los residuos y químicos dañan su vida.","warning"],["¿Ahorrar agua protege a todos?",true,"Preserva recursos para el futuro.","water"]],
    [["¿Los fertilizantes pueden contaminar la cuenca?",true,"Llegan al agua con la lluvia.","science"],["¿Observar animales es mejor que atraparlos?",true,"Conservamos sin alterar sus hogares.","pets"],["¿Una ribera forestada reduce sedimentos?",true,"La vegetación filtra y fija el suelo.","forest"],["¿El plástico se degrada en pocas horas?",false,"Puede tardar muchos años.","recycling"],["¿El consumo responsable incluye reparar fugas?",true,"Evita pérdidas continuas de agua.","build"],["¿El aceite usado puede ir al alcantarillado?",false,"Debe llevarse a un punto especializado.","warning"],["¿Una acción individual no afecta al río?",false,"Muchas acciones pequeñas generan cambios grandes.","groups"],["¿La educación ambiental ayuda a prevenir daños?",true,"Permite tomar decisiones informadas.","school"]],
    [["¿La restauración ribereña recupera funciones ecológicas?",true,"Favorece suelo, hábitat y calidad del agua.","forest"],["¿La contaminación puntual tiene una fuente identificable?",true,"Puede originarse en una descarga concreta.","place"],["¿Toda capa vegetal es igualmente útil para la ribera?",false,"La vegetación nativa ofrece mejor equilibrio.","eco"],["¿La biodiversidad puede indicar salud ambiental?",true,"La variedad refleja condiciones del ecosistema.","pets"],["¿La economía circular evita fabricar desde cero?",true,"Reutiliza y recicla materiales existentes.","loop"],["¿Los microplásticos pueden ingresar a la cadena alimenticia?",true,"Afectan organismos y ecosistemas.","science"],["¿Conservar una cuenca es tarea exclusiva del municipio?",false,"Requiere comunidad, instituciones y empresas.","groups"],["¿El monitoreo permite comparar cambios?",true,"Ayuda a evaluar acciones de prevención.","analytics"],["¿Reducir, reutilizar y reciclar tienen el mismo impacto?",false,"Reducir evita generar el residuo.","recycling"],["¿Los ríos pueden recuperarse con acciones sostenidas?",true,"La restauración y prevención producen mejoras.","water"]]
  ],
  "memoria": [
    ["RÍO",0,"water"],
    ["AGUA",0,"water_drop"],
    ["PEZ",1,"set_meal"],
    ["ALETAS",1,"pets"],
    ["ÁRBOL",2,"park"],
    ["RAÍCES",2,"grass"],
    ["BASURA",3,"delete"],
    ["TACHO",3,"recycling"],
    ["RANA",4,"pest_control"],
    ["HUMEDAL",4,"waves"],
    ["PLANTA",5,"eco"],
    ["OXÍGENO",5,"air"],
    ["BOTELLA",6,"local_drink"],
    ["PLÁSTICO",6,"recycling"],
    ["GOTA",7,"water_drop"],
    ["CAUCE",7,"water"],
    ["AVE",8,"flutter_dash"],
    ["NIDO",8,"home"],
    ["LIMPIO",9,"clean_hands"],
    ["SIN BASURA",9,"waves"],
    ["BOSQUE",10,"forest"],
    ["SUELO",10,"landscape"],
    ["RECICLA",11,"recycling"],
    ["SEPARA",11,"category"]
  ],
  "clasifica": [
    ["BOTELLA DE PLÁSTICO",1,"water_drop"],
    ["HOJA DE CUADERNO",0,"description_outlined"],
    ["CÁSCARA DE BANANA",2,"eco"],
    ["ENVASE PLÁSTICO",1,"takeout_dining"],
    ["PERIÓDICO",0,"newspaper"],
    ["CORTEZA",2,"park"],
    ["FRASCO DE PLÁSTICO",1,"inventory_2"],
    ["CARTÓN",0,"inventory"],
    ["HUESO DE FRUTA",2,"eco"],
    ["VASO DE PLÁSTICO",1,"local_drink"],
    ["SOBRE USADO",0,"mail"],
    ["CÁSCARA DE NARANJA",2,"cleaning_services"],
    ["BOLSA PLÁSTICA",1,"shopping_bag"],
    ["TAPAS PLÁSTICAS",1,"circle"],
    ["RESTOS DE VERDURA",2,"grass"]
  ],
  "limpieza": [
    ["botella","Botella de plástico",true],
    ["papel","Papel",true],
    ["lata","Lata de aluminio",true],
    ["flor","Flor",false],
    ["animal","Animal",false],
    ["lata2","Lata",true],
    ["papel2","Papel",true],
    ["botella2","Botella",true],
    ["funda","Funda",true],
    ["vidrio","Vidrio",true],
    ["tapita","Tapita",true],
    ["carton","Cartón",true],
    ["vaso","Vaso",true],
    ["bolsa","Bolsa",true],
    ["guante","Guante",true],
    ["envase","Envase",true],
    ["tela","Tela",true],
    ["cable","Cable",true],
    ["cascaron","Cáscara",true],
    ["metal","Metal",true],
    ["bateria","Batería",true],
    ["juguete","Juguete",true]
  ],
  "viaje": [
    ["ANTES","El río en sus orígenes","Los ríos han sido importantes para la vida y los ecosistemas de nuestra región."],
    ["HISTORIA","Los puentes de Loja","Los puentes conectan distintos sectores de la ciudad y permiten cruzar los cauces."],
    ["HOY","Cuidamos el Malacatos","Podemos proteger el río evitando arrojar residuos y respetando la vegetación."]
  ],
  "descubre": [
    ["ÁRBOL","park_outlined"],
    ["PUENTE","architecture"],
    ["RÍO","water"],
    ["ANIMALES","pets"]
  ],
  "recoge": [
    ["BOTELLA","water_drop"],
    ["ENVASE","takeout_dining_outlined"],
    ["BOLSA","shopping_bag_outlined"]
  ],
  "album": [
    ["Colibrí","flutter_dash",4292396543],
    ["Sauce","park",4290769366],
    ["Trucha","set_meal_outlined",4290572285],
    ["Nutria","pets",4294961083]
  ],
  "ayuda": [
    ["A","¡Al tacho de reciclaje!",0],
    ["B","La dejo en el suelo",1],
    ["C","La lanzo al río",2]
  ],
  "estacion1": [
    ["local_drink_outlined","Botella"],
    ["shopping_bag_outlined","Funda"],
    ["park_outlined","Árbol"],
    ["delete_outline","Contenedor"],
    ["water_outlined","Desagüe"],
    ["grass_outlined","Área verde"]
  ],
  "estacion2": [
    "Calle alta",
    "Desagüe",
    "Parte baja"
  ],
  "estacion5": [
    "Separar residuos",
    "Reconocer una parte baja sin acercarse al agua",
    "Preparar avisos e indicaciones oficiales"
  ],
  "temas": [
    ["AGUA Y VIDA","¡A cuidar nuestro río!","water_drop"],
    ["NATURALEZA","Animales y plantas","park"],
    ["HISTORIA DE LOJA","Descubre el pasado","history_edu"],
    ["GUARDIÁN EXPERTO","¡El gran reto final!","emoji_events"],
    ["MAESTRO DEL AGUA","Conserva y aprende","workspace_premium"]
  ],
  "rio": {"dato":"Los ríos son importantes para las personas, las plantas y los animales. ¡El agua es vida!","reto":"No arrojes basura al río y cuida los árboles."},
  "ayudaPregunta": [
    "¡Encontraste una botella!",
    "¿Qué hacemos con ella?",
    0
  ],
  "introSauces": "Basado en diez entrevistas anónimas: moradores reportaron agua y residuos que bajan desde calles altas, acumulación cerca de la parada, dificultades para caminar y afectaciones al transporte y al comercio. Son testimonios comunitarios, no una verificación técnica ni una atribución automática a El Niño."
}
$contenido$::jsonb);

-- Se publican únicamente mediciones y retos fechados. En ausencia de una
-- publicación de hoy el cliente conserva el material atemporal del catálogo.
create table alojario_private.river_daily (
  day date primary key,
  challenge text check (char_length(btrim(challenge)) between 1 and 240),
  temperature_c numeric(4,1) check (temperature_c between -90 and 60),
  observed_at timestamptz,
  source text,
  check (challenge is not null or temperature_c is not null),
  check (
    (temperature_c is null and observed_at is null and source is null)
    or (temperature_c is not null and observed_at is not null and source is not null
        and char_length(btrim(source)) between 1 and 100
        and (observed_at at time zone 'America/Guayaquil')::date=day)
  )
);
revoke all on alojario_private.river_daily from public, anon, authenticated;

-- La sopa usa la misma lista de objetivos que verifica la RPC de guardado.
create function public.alojario_game_catalog()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  edicion alojario_private.education%rowtype;
begin
  if auth.uid() is null then raise exception 'Debes iniciar sesión'; end if;
  select * into edicion from alojario_private.education
    where published_at <= now() order by revision desc limit 1;
  if found and exists (
    select 1 from alojario_private.catalog c
    where c.palabras is not null and to_jsonb(c.palabras) is distinct from (
      select jsonb_agg(item->0 order by pos)
      from jsonb_array_elements(edicion.content->'sopa'->(c.nivel-1)->3)
        with ordinality as palabras(item,pos)
    )
  ) then raise exception 'Objetivos de sopa incompatibles'; end if;
  return jsonb_build_object(
    'revision',edicion.revision, 'content',edicion.content,
    'today',(select jsonb_build_object(
        'day',day, 'challenge',challenge,
        'weather',case when observed_at<=now() then jsonb_build_object(
          'temperature',temperature_c,'source',source,
          'time',to_char(observed_at at time zone 'America/Guayaquil','HH24:MI')
        ) end
      ) from alojario_private.river_daily
      where day=(now() at time zone 'America/Guayaquil')::date),
    'rewards',(select jsonb_object_agg(id,reward) from alojario_private.catalog
               where reward is not null),
    'accessories',coalesce((select jsonb_agg(jsonb_build_object(
        'id',id,'name',name,'price',price) order by position)
      from alojario_private.accessories),'[]'::jsonb)
  );
end;
$$;

-- El cliente nuevo confirma el precio que vio. Se conserva la firma anterior
-- para clientes instalados, siempre con el precio autorizado en el servidor.
create function public.alojario_purchase_at_price(p_accessory_id text, p_price int)
returns text language plpgsql security definer set search_path = '' as $$
declare
  uid_actual uuid := auth.uid();
  precio int;
  saldo int;
begin
  if uid_actual is null then raise exception 'Debes iniciar sesión'; end if;
  select price into precio from alojario_private.accessories
    where id=p_accessory_id for share;
  if not found then return 'invalido'; end if;
  if precio is distinct from p_price then return 'precio_cambiado'; end if;
  select drop_balance into saldo from public.player_profiles
    where user_id=uid_actual for update;
  if not found then return 'invalido'; end if;
  if exists(select 1 from public.player_inventory
            where user_id=uid_actual and accessory_id=p_accessory_id) then
    return 'ya_comprado';
  end if;
  if saldo < precio then return 'saldo_insuficiente'; end if;
  insert into public.player_inventory(user_id,accessory_id)
    values(uid_actual,p_accessory_id);
  update public.player_profiles set
    drop_balance=drop_balance-precio,
    equipped_back=case when p_accessory_id='mochila' then p_accessory_id else equipped_back end,
    equipped_accessory=case when p_accessory_id='mochila' then equipped_accessory else p_accessory_id end,
    updated_at=now()
  where user_id=uid_actual;
  return 'comprado';
end;
$$;

create or replace function public.alojario_purchase_accessory(p_accessory_id text)
returns text language sql security definer set search_path = '' as $$
  select public.alojario_purchase_at_price(p_accessory_id,
    (select price from alojario_private.accessories where id=p_accessory_id));
$$;

create index player_profiles_league_positive on public.player_profiles(league_points desc)
  where league_points > 0;

-- Clasificación densa por puntajes distintos. No se entrega ningún apodo o UUID.
create function public.alojario_league()
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  puntos int;
begin
  select league_points into puntos from public.player_profiles where user_id=auth.uid();
  if not found then raise exception 'Crea un perfil primero'; end if;
  return jsonb_build_object(
    'points', puntos,
    'rank', case when puntos > 0 then
      (select 1 + count(distinct league_points) from public.player_profiles
       where league_points > puntos) end,
    'podium', array(select distinct league_points from public.player_profiles
                    where league_points > 0 order by league_points desc limit 3)
  );
end;
$$;

revoke all on function public.alojario_league(), public.alojario_game_catalog(),
  public.alojario_purchase_at_price(text,int), public.alojario_purchase_accessory(text)
  from public, anon, authenticated;
grant execute on function public.alojario_league(), public.alojario_game_catalog(),
  public.alojario_purchase_at_price(text,int), public.alojario_purchase_accessory(text)
  to authenticated;
commit;
