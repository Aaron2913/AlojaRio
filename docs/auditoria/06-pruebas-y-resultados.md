# Pruebas y resultados

## Fase 13 · Sincronización del juego

En modo nube, Supabase confirma el progreso, las compras y el perfil. El [repositorio del jugador](../../lib/features/jugador/data/repositories/supabase_jugador_repository.dart) conserva en memoria la última combinación válida de catálogo y perfil. Las dos consultas se validan antes de mostrar los cambios. Si falla una, se conserva la vista anterior y se ofrece un reintento. El almacenamiento de partidas en preferencias sigue limitado a la demostración local.

| Acción | Qué se actualiza |
| --- | --- |
| Crear el perfil, editar el apodo o cambiar de compañero | La pantalla recibe el perfil confirmado. Una selección de compañero sin guardar se conserva durante una lectura externa. |
| Volver al mapa o las pestañas principales | Las vistas observan el estado compartido, incluidos el saldo, los premios y el resumen de barrios. Cambiar de pestaña no exige una consulta nueva. |
| Consultar o borrar una partida | Al abrir o actualizar la lista se consultan el perfil y las marcas de versión. Tras confirmar un borrado se vuelven a consultar las partidas restantes. Si falla esa lectura, el reintento solo consulta. |
| Pulsar **Actualizar datos** o deslizar hacia abajo | Las cuatro pestañas admiten la actualización manual. El [controlador](../../lib/features/jugador/presentation/state/jugador_controller.dart) comparte las peticiones de recarga consecutivas. Si se intercala una escritura, la lectura siguiente espera a que termine. |
| Volver del segundo plano | [Inicio](../../lib/features/inicio/presentation/pages/inicio.dart) espera a que la pantalla principal esté visible. El observador se retira al cerrar la vista. Al cerrar la sesión se descartan los resultados tardíos. |

El juego carece de listas de favoritos y reservas. Los flujos comprobados cubren al compañero elegido y las partidas pendientes. Se mantuvo la sincronización por eventos y por petición del jugador. Los cambios desde otro dispositivo se ven en la próxima consulta. No se añadieron canales de Supabase Realtime ni consultas periódicas.

Las [pruebas de actualización](../../test/actualizacion_datos_test.dart) usan un servidor simulado. Se pueden repetir con `flutter test --no-pub test/actualizacion_datos_test.dart`. Para la suite completa se utiliza el contrato local de PostgreSQL descrito en las fases 11 y 12.

### Resultados locales de la fase 13

- `flutter analyze --no-pub` terminó sin incidencias.
- Pasaron **178 de 178 pruebas**, incluidas las 11 nuevas de sincronización. La suite reutilizó las respuestas sintéticas de PostgreSQL de la fase 12 con `CONTRATO_POSTGRES=true`.
- La compilación web de publicación con configuración local pasó la [verificación del cliente](../../tool/verificar-catalogo-web.ps1). Se encontraron las referencias a las diez funciones remotas y al almacenamiento de fotos. No aparecieron los textos de demostración que busca el verificador.
- La prueba entre dos dispositivos con un proyecto Supabase alojado y la ejecución nativa con el SDK de Android siguen pendientes. No se accedió a producción ni se publicó el juego.

## Fase 11 · Búsqueda y disponibilidad

En **Mapa → Buscar barrios y juegos** se pueden combinar palabras de un barrio, zona, río y juego. Por ejemplo, `amable maria` encuentra Amable María. Desde una zona se abre la misma lista con esa zona seleccionada. **Filtros** permite combinar zona, río, juego y avance de la historia. El botón de aplicación anticipa el número de resultados. Cerrar el panel descarta los cambios del panel. **Limpiar todo** restaura la lista completa.

- El [buscador](../../lib/features/explorar/domain/usecases/buscar_barrios.dart) conserva el orden de la edición publicada. Las opciones se obtienen de los barrios de esa edición. Una confluencia pertenece a ambos ríos. El número de sectores de cada zona se recalcula con el catálogo.
- El avance distingue historias por empezar, en curso y completadas a partir de los pasos y las actividades del jugador. Completar la historia y completar su minijuego son sucesos independientes. El desbloqueo de niveles sigue usando los requisitos de cada juego.
- En **Premios → Tienda de gotitas**, la opción **Puedo comprar** compara el saldo gastable con cada precio publicado y excluye lo ya adquirido. **Mis accesorios** muestra los artículos propios del catálogo. El [orden por precio](../../lib/features/premios/domain/consultar_tienda.dart) se aplica sobre una copia. Se puede volver al orden original. El servidor vuelve a verificar la compra al confirmarla.
- El filtrado se ejecuta sobre la edición completa que ya recibe el cliente. Escribir una letra no genera una consulta remota. Los términos se conservan al regresar de una historia y durante la actualización manual. Los filtros duran hasta cerrar esa pantalla. Se distingue entre una publicación vacía y una consulta sin coincidencias.
- El juego no tiene reservas, habitaciones, servicios de alojamiento, calificaciones, listas de favoritos ni un catálogo paginado. No se añadieron datos comerciales ni reglas de disponibilidad ficticias.

Las [pruebas del buscador y tienda](../../test/busqueda_disponibilidad_test.dart) cubren cambios de edición, acentos, confluencias, progreso, ausencia de resultados, cancelación, limpieza y compras con saldo exacto. El [contrato de PostgreSQL](../../test/esquema_sql_test.dart) comprueba también el filtro de historias en curso y el inventario con respuestas de la base temporal.

## Fase 12 · Administración del catálogo educativo

La vía administrativa existente es el editor SQL con acceso autorizado. La app de jugadores conserva la sesión de invitado. No se crearon cuentas administrativas, roles, políticas, funciones públicas ni tablas adicionales. Las funciones de propietarios de alojamientos quedan fuera del juego.

El [resumen administrativo](../../supabase/resumen_administrativo.sql) es una consulta de solo lectura. Devuelve la revisión publicada, las ediciones programadas, los barrios por zona, las fotos vigentes, la presencia del reto diario, precios, perfiles, actividades, avances e inventario. Omite nombres e identificadores de jugadores. Las gotitas gastadas se suman únicamente cuando existe el precio pagado. El informe cuenta por separado las adquisiciones antiguas sin ese dato.

La [prueba de publicación](../../supabase/tests/administracion.sql) verifica que una revisión futura queda oculta, que el jugador carece de permiso para editar el catálogo y que la misma sesión recibe los cambios publicados al consultar de nuevo. La [prueba de recarga en Flutter](../../test/catalogo_liga_test.dart) comprueba que un cambio de nombre llega al buscador tras actualizar. La publicación no exige recompilar si se conserva el contrato del cliente. El botón **Actualizar catálogo** vuelve a consultar la edición y el perfil. La tienda dispone de **Actualizar tienda**. No se añadieron suscripciones en tiempo real.

### Resultados locales de las fases 11 y 12

| Comprobación | Resultado |
| --- | --- |
| PostgreSQL 16.16 temporal | Se aplicaron las 13 migraciones. Pasaron el resumen administrativo, las pruebas de publicación, permisos, integridad y concurrencia. |
| Análisis de Flutter | Sin incidencias |
| Pruebas de Flutter | 167 de 167 aprobadas con el contrato local. Incluyen ocho pruebas del buscador y tienda y una de recarga de la publicación. |
| Revisión visual | Se revisaron capturas a 390 × 844 del buscador, el panel de filtros y la tienda en modo local. |
| Distribución web | Compilación correcta con configuración de prueba. El verificador detectó las diez RPC y el bucket sin los textos de demostración buscados. |

La validación empleó una base temporal, sesiones simuladas y contenido de prueba. No se accedió a producción ni se publicó la aplicación. Quedan pendientes la integración con un proyecto Supabase alojado y la prueba nativa con el SDK Android.

### Reproducir la validación

Desde la carpeta de Flutter, en PowerShell 7, ajusta la ruta a los binarios de PostgreSQL si es necesario. El script crea una instancia temporal aislada con datos de prueba. La [guía de PostgreSQL](../../supabase/FASE_3.md) explica el entorno.

```powershell
.\supabase\tests\probar-local.ps1 -PgBin 'C:\Program Files\PostgreSQL\16\bin' -ExportarContrato
flutter analyze --no-pub
flutter test --no-pub test/busqueda_disponibilidad_test.dart
flutter test --no-pub --dart-define=CONTRATO_POSTGRES=true
```

## Fase 10 · Experiencia de usuario y diseño adaptable

| Verificación | Resultado |
| --- | --- |
| Análisis de Flutter | Sin incidencias |
| Nuevas pruebas de diseño y accesibilidad | 33 de 33 aprobadas |
| Suite completa con respuestas sintéticas de PostgreSQL local | 158 de 158 aprobadas, incluidas las 33 nuevas |
| Web de distribución con configuración simulada | Compilación correcta. El [verificador del cliente](../../tool/verificar-catalogo-web.ps1) detectó las diez funciones y el bucket esperados, sin los textos de demostración buscados. |
| APK de depuración | Bloqueado por falta del SDK de Android |

Los comandos de análisis, contrato y compilación web coinciden con los de la fase 9 al final del informe. No se publicó la aplicación ni se accedió a Supabase de producción.

El [tema del juego](../../lib/core/theme/app_theme.dart) conserva los colores del río y de los personajes. El texto sobre turquesa ahora usa azul marino. Se oscureció el azul de las etiquetas y se aclaró el violeta de las tarjetas. La [prueba de contraste](../../test/diseno_adaptable_test.dart) exige una relación mínima de 4,5 a 1 en once pares de colores del tema.

### Qué cambió

- El registro usa desplazamiento y alturas según el contenido. Muestra el límite del apodo, el error junto al campo y el estado de guardado del compañero. Los diálogos permiten desplazar su contenido. Las acciones de borrar una partida, salir de la cuenta y descartar cambios mantienen su confirmación.
- La misión de Inicio separa los botones del texto y la ilustración. La barra inferior crece con las etiquetas y el contenido principal tiene un ancho máximo de 760 píxeles lógicos. El registro usa un máximo de 540 y el mapa mágico de 680.
- Las [tarjetas compartidas](../../lib/core/widgets/figma_page.dart) de retos y tienda se distribuyen en una, dos o tres columnas según el espacio y la escala de letra. Los indicadores de progreso de las trivias, Mito o verdad y Sopa de letras pueden ocupar otra línea.
- El [componente de estado](../../lib/core/widgets/estado_contenido.dart) distingue la espera, las listas vacías, el fallo de conexión, otros errores y el éxito con texto e indicadores visuales. Los datos disponibles se muestran en las vistas correspondientes. El aviso de conexión depende de la respuesta de la operación, sin sondeos externos. Los reintentos de inicio y liga evitan solicitudes duplicadas.
- Los encabezados, los destinos del mapa y el saldo incluyen información para lectores de pantalla. Se respetan las preferencias de movimiento reducido en el agua, Goti al iniciar y la mascota guía. El mapa espera a que el jugador complete el toque para abrir una zona.

### Cobertura

La [suite de interfaz](../../test/diseno_adaptable_test.dart) se ejecuta con el tema Android de Flutter. Los tamaños se expresan en píxeles lógicos.

| Escenario | Comprobación |
| --- | --- |
| 320 × 568 al 140 % | Se recorre el contenido de 24 vistas, incluidas las cuatro pestañas, el registro, la tienda, los retos y nueve pantallas de juego. Se comprueba el final del desplazamiento y Flutter detecta desbordamientos de diseño. |
| 320 × 568 y 360 × 640 con teclado simulado | Error y envío del apodo en el registro, edición y guardado desde el perfil. |
| 640 × 320 al 140 % | El diálogo de descarte permite seguir editando en horizontal. |
| 360 × 740 al 200 % | Se puede cambiar entre las cuatro pestañas y recorrer su contenido. |
| 1280 × 800 | Ancho de lectura, etiquetas semánticas y tamaño de las áreas táctiles con las guías de Flutter en Inicio. |
| Mapa y acceso | Arrastrar tras una pausa no abre una zona. El agua se detiene con movimiento reducido. Un error de red se distingue de un error general sin exponer detalles internos. |

También se revisaron capturas de desarrollo a 390 × 844 con Roboto y fuentes de símbolos locales para Inicio, apodo, compañero, mapa y juegos. Estas comprobaciones cubren los tamaños y recorridos indicados. Quedan pendientes TalkBack, teclado nativo y orientación en Android real.

### Comprobación de Android

`flutter doctor -v` informó que falta el SDK de Android y no detectó ningún dispositivo Android. El intento de generar el APK de depuración terminó con `No Android SDK found`. El [manifiesto](../../android/app/src/main/AndroidManifest.xml) configura `adjustResize` para el teclado. La validación nativa sigue pendiente.

Para repetir la comprobación, configura el SDK de Android en la máquina de desarrollo y revisa sus licencias. Si ya está instalado en otra carpeta, indica su ubicación con `flutter config --android-sdk "RUTA_DEL_SDK"`. Con un emulador activo o un teléfono de pruebas conectado, ejecuta desde la raíz de Flutter lo siguiente.

```powershell
flutter doctor -v
flutter devices
flutter test --no-pub test/diseno_adaptable_test.dart
flutter build apk --debug --no-pub --dart-define=ALOJARIO_DEMO=true
flutter run -d ID_DEL_DISPOSITIVO --dart-define=ALOJARIO_DEMO=true
```

Reemplaza `ID_DEL_DISPOSITIVO` por el identificador que muestra `flutter devices`. Verifica el registro con el teclado abierto, el cambio de orientación, la lectura de las pestañas con TalkBack y la cancelación del borrado de una partida de prueba.

## Fase 9 · Navegación de Guardianes del Agua de Loja

La revisión siguió las rutas desde `lib/main.dart` y comprobó los principales recorridos con widgets de Flutter, preferencias simuladas y contenido local. Los [ocho recorridos nuevos](../../test/recorridos_navegacion_test.dart) usan los botones, las pestañas y el evento Atrás del sistema. El registro crea un perfil de juego con apodo y compañero. En el modo conectado el acceso previo es una sesión anónima de Supabase.

### Resultados locales

| Comprobación | Resultado |
| --- | --- |
| Análisis estático de Flutter | Sin incidencias |
| Recorridos nuevos de navegación | 8 de 8 aprobados |
| Suite completa con contrato de PostgreSQL local | 125 de 125 aprobadas, incluidos los ocho recorridos |
| Distribución web con configuración simulada | Compilación correcta en `build/web-prueba-catalogo` |
| [Verificación del JavaScript generado](../../tool/verificar-catalogo-web.ps1) | Contiene las referencias a las diez funciones remotas comprobadas y al bucket de fotos. No se detectaron los textos de demostración buscados. |

La compilación no se publicó. El análisis del JavaScript comprueba referencias en el cliente. Las llamadas al servidor real quedan fuera de esta verificación.

### Recorridos comprobados

| Recorrido | Resultado esperado y comprobado | Pruebas |
| --- | --- | --- |
| Acceso, inicio y cierre | Un error inicial permite reintentar. El primer acceso espera la elección de invitado. Al perder la sesión se eliminan las pantallas privadas y los diálogos. Cerrar la sesión no crea otra cuenta. | [Sesión simulada](../../test/sesion_juego_test.dart) y [arranque](../../test/sincronizacion_test.dart) |
| Bienvenida, apodo y compañero | Dos toques rápidos abren un solo formulario. Se puede seguir editando el apodo, descartar la selección de compañero y terminar en Inicio sin volver al registro con Atrás. | [Registro](../../test/recorridos_navegacion_test.dart) |
| Inicio y pestañas | Se recuperan el desplazamiento y la expansión de Más aventuras. Una trivia pendiente de confirmación sigue disponible al volver desde otra pantalla. | [Pestañas](../../test/recorridos_navegacion_test.dart) y [reintentos](../../test/navegacion_test.dart) |
| Mapa, zonas e historias | El mapa mágico abre Sur, Centro y Norte. Se completa una historia de la zona norte, se abre su juego y Atrás regresa a los barrios. Desde el mapa de misiones se llega directamente a La Tebaida y a la zona centro. | [Mapa y barrios](../../test/recorridos_navegacion_test.dart) |
| Guía, zonas y viaje al pasado | La guía lleva al mapa. Las opciones de exploración abren zonas, retos y épocas. Al guardar la última época la confirmación queda dentro de la tarjeta y Volver responde de inmediato. | [Exploración](../../test/recorridos_navegacion_test.dart) |
| Río de hoy y La Tebaida | Se accede a la historia y a los cuatro retos, incluida la decisión sobre cómo ayudar. El cierre registra la misión y vuelve al mapa sin dejar pantallas intermedias. | [Misión completa](../../test/recorridos_navegacion_test.dart) |
| Juegos y niveles | Sauces Norte conserva la pestaña de origen. El crucigrama mantiene el texto entre pistas y avisa antes de descartarlo. Se prueban los niveles bloqueados, la repetición y la reanudación. | [Juegos](../../test/recorridos_navegacion_test.dart), [niveles](../../test/partidas_niveles_test.dart), [limpieza](../../test/limpia_rio_widget_test.dart) y [sopa](../../test/sopa_letras_widget_test.dart) |
| Perfil y partidas | El apodo guardado aparece en el perfil y en Inicio. Atrás, actualizar y cambiar de pestaña avisan si queda un compañero por confirmar. Cancelar el descarte conserva la partida pendiente. | [Perfil](../../test/recorridos_navegacion_test.dart) y [operaciones](../../test/operaciones_jugador_test.dart) |
| Premios, tienda y liga | Listo y la flecha regresan a Premios. La tienda permite volver a equipar un accesorio adquirido. La liga maneja la lista vacía y el reintento. | [Premios](../../test/recorridos_navegacion_test.dart), [tienda](../../test/operaciones_jugador_test.dart) y [liga](../../test/catalogo_liga_test.dart) |

### Decisiones y límites

- La [navegación compartida](../../lib/core/navigation/navegacion.dart) ignora solicitudes de apertura desde rutas que dejaron de estar activas. Las historias y los retos terminados se reemplazan al avanzar. La [protección de salida](../../lib/core/navigation/salida_protegida.dart) permite seguir editando, confirmar el descarte o esperar el guardado.
- El borrador de una pista dura lo que dure la partida abierta. Si se confirma la salida, se descarta el texto sin comprobar. La posición de cada pestaña se conserva mientras existe la misma pantalla de Inicio.
- De 115 archivos Dart en `lib`, 109 son alcanzables por importación o exportación desde `main.dart`. Se conservaron los cinco archivos del recorrido histórico de zonas y la antigua pantalla `Premios`. El juego utiliza el catálogo de barrios y `TabPremios`. La búsqueda de acciones vacías en `onTap` y `onPressed` no encontró coincidencias. El análisis de dependencias y los recorridos seleccionados no certifican todas las combinaciones posibles de botones, pantallas y datos.
- La aplicación expone un perfil de jugador. El control de acceso a módulos de otros roles no aplica. Las pruebas de acceso usan una sesión simulada. Queda pendiente comprobar la sesión real, la sincronización en un proyecto Supabase de pruebas y los gestos en un dispositivo físico. La [guía de ejecución](07-configuracion-y-ejecucion.md) detalla la configuración.

### Cómo repetir la comprobación

Ejecuta los comandos desde la carpeta de `pubspec.yaml` con las dependencias instaladas. Para la suite con contrato se necesita `build/contrato-postgres.json`, generado con la [guía de PostgreSQL local](../../supabase/FASE_3.md).

```powershell
flutter analyze --no-pub
flutter test --no-pub test/recorridos_navegacion_test.dart
flutter test --no-pub --dart-define=CONTRATO_POSTGRES=true
flutter build web --release --no-pub --no-wasm-dry-run --output=build/web-prueba-catalogo --dart-define=SUPABASE_URL=http://127.0.0.1:54321 --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_prueba_local
.\tool\verificar-catalogo-web.ps1 -Directorio build/web-prueba-catalogo
```
