# Persistencia de Guardianes del Agua de Loja

## Fase 3

En el modo conectado, Supabase Auth identifica la sesión anónima y PostgreSQL conserva los datos del jugador. El repositorio de Flutter mantiene en memoria la última lectura válida. La demostración de desarrollo guarda un perfil aparte en el dispositivo. Perder la sesión anónima impide recuperar el perfil remoto si la cuenta carece de un método de acceso vinculado.

### Diagnóstico y cambios

| Gravedad | Hallazgo | Corrección |
| --- | --- | --- |
| Alta | Tres consultas por separado podían mostrar el saldo de un momento y las compras o premios de otro. | `alojario_player_state()` devuelve el perfil, las actividades, el inventario y los pasos pendientes en una sola consulta bajo RLS. Flutter valida el conjunto antes de sustituir la copia en memoria. |
| Media | Al salir de los retos de colección de La Tebaida, las historias o Viaje al pasado se perdía el punto alcanzado. | `alojario_save_exploration` valida la edición, la actividad y el índice. Combina elementos sin repetirlos y exige orden en las historias. |
| Media | La trivia por niveles solo conservaba la finalización y el premio. | Se guarda el máximo de aciertos de cada nivel superado. Repetirlo permite mejorar el récord sin recibir otro pago. El selector de niveles muestra el mejor resultado conocido. |
| Media | El precio actual del catálogo no permite conocer cuánto se descontó en una compra anterior. | Un disparador de inserción captura el precio del artículo en la transacción de compra. La tienda muestra el dato al mantener pulsado el artículo o situar el cursor sobre él. |

La [novena migración](../../supabase/migrations/202612190002_estado_jugador.sql) amplía las tablas existentes. Los importes y récords antiguos desconocidos quedan en `NULL`. Se conservan las compras, los saldos y los premios anteriores. El registro de una actividad terminada prevalece sobre los pasos que quedaron guardados. Si la aplicación se cierra tras el último elemento y antes del pago, al reabrir ese reto se vuelve a solicitar la finalización.

### Datos y relaciones

| Registro | Identidad y contenido |
| --- | --- |
| `auth.users` → `player_profiles` | A lo sumo un perfil por cuenta. Apodo, mascota, equipo, saldo, puntos de liga, estrellas y resultados de la trivia clásica. |
| `player_profiles` → `player_activities` | Una fila por jugador y actividad. Fecha, recompensa y `best_score` para los niveles de trivia. |
| `player_profiles` → `player_inventory` | Una fila por jugador y accesorio. Fecha y `price_paid` en gotitas. |
| `player_profiles` → `player_game_progress` | Una fila por jugador y juego, nivel o actividad. Para el mapa contiene la versión del formato, la edición y los pasos confirmados. |
| `alojario_private.catalog` | Vista de requisitos, premios, límites y equivalencias de actividades anteriores. |
| `alojario_private.education`, `accessories` y `river_daily` | Ediciones del contenido, precios de oferta y datos diarios disponibles. |

El nivel de guardián se calcula a partir de actividades únicas y sus equivalencias históricas. La liga obtiene el puesto y los puntajes distintos desde PostgreSQL. Las compras descuentan saldo y conservan los puntos de liga. Las partidas de mayor tamaño se leen solo cuando se entra al juego. La lectura conjunta reduce de tres a una las solicitudes para recuperar el perfil con actividades e inventario. La consulta del catálogo sigue siendo independiente. No se midió la latencia en una red real.

### Implementación y pruebas

- [Fuente de Supabase](../../lib/features/jugador/data/datasources/supabase_jugador_datasource.dart), [repositorio](../../lib/features/jugador/data/repositories/supabase_jugador_repository.dart) y [validación del perfil](../../lib/features/jugador/data/models/perfil_supabase.dart).
- [Controlador](../../lib/features/jugador/presentation/state/jugador_controller.dart), [retos](../../lib/features/retos/presentation/pages/retos_sector.dart), [historias](../../lib/features/explorar/presentation/pages/historia_barrio_page.dart) y [viaje](../../lib/features/explorar/presentation/pages/aventura_pages.dart).
- [Pruebas de Flutter](../../test/estado_jugador_test.dart) y [contratos de PostgreSQL](../../supabase/tests/estado_jugador.sql).

Desde la carpeta de `pubspec.yaml`, en PowerShell con Flutter y PostgreSQL 16 instalados, ejecuta las comprobaciones locales.

```powershell
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
.\supabase\tests\probar-local.ps1 -PgBin 'C:\Program Files\PostgreSQL\16\bin'
```

El analizador terminó sin incidencias. Pasaron 85 pruebas de Flutter, incluidas seis nuevas. La instancia temporal de PostgreSQL 16 aplicó las nueve migraciones y superó las comprobaciones de historial, aislamiento por usuario, reintentos, pasos fuera de orden, mejora de récords, precio original y concurrencia. El script simula los roles y la identidad de Supabase.

La compilación web de distribución terminó correctamente con una URL local y una clave ficticia. La comprobación del JavaScript detectó las cinco llamadas esperadas de catálogo, liga, compra, perfil y exploración. Ninguno de los textos de demostración buscados apareció en el archivo. Para reproducir esta comprobación sin credenciales reales, ejecuta ambos comandos en PowerShell.

```powershell
flutter build web --release --no-pub --no-wasm-dry-run --output=build/web-prueba-catalogo --dart-define=SUPABASE_URL=http://127.0.0.1:54321 --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_prueba_local
.\tool\verificar-catalogo-web.ps1 -Directorio build/web-prueba-catalogo
```

### Instalación y límites

Antes de iniciar el cliente conectado, revisa el respaldo y el historial y aplica solo las [migraciones pendientes en orden](../../supabase/FASE_3.md) en una instancia de pruebas. Para la versión actual, consulta también los pasos de la [fase 4](#fase-4). Sigue la [prueba de dos sesiones](../../supabase/FASE_3.md#bases-existentes-y-compatibilidad) y la [guía de instalación](../../SUPABASE_GUIA_DE_INSTALACION.md).

Quedan pendientes la validación con Auth y PostgREST en un proyecto alojado y la verificación independiente de los retos que comunican solo el resultado final. El mapa utiliza índices dentro de cada actividad. Al reordenar o retirar elementos de una edición publicada hay que preservar la correspondencia de los pasos anteriores o migrarlos. No se modificó ninguna base remota.

## Fase 4

La auditoría se realizó sobre el esquema que resulta de aplicar los archivos del repositorio en PostgreSQL 16.16. Se utilizó una instancia temporal con identidades de prueba y un historial anterior a la migración 7. No se consultó ni modificó la instancia alojada.

### Diferencias corregidas

| Gravedad | Problema encontrado | Cambio |
| --- | --- | --- |
| Alta | Las funciones de compra y equipo comprobaban el inventario, pero las columnas del perfil admitían accesorios ajenos. También admitían la mochila como accesorio de cabeza. | Dos claves foráneas compuestas por jugador y accesorio exigen la compra propia. La mochila solo se admite en la espalda. Se mantiene la eliminación en cascada desde Auth. |
| Media | El inventario admitía un identificador conocido aunque faltara la fila de la tienda. | La clave foránea hacia `alojario_private.accessories` protege la relación. El índice por artículo complementa la clave primaria por jugador y artículo. La retirada de artículos comprados requiere preservar la referencia. |
| Media | El registro aceptaba apodos con controles internos o compuestos por espacios Unicode. El puntaje más reciente podía superar el récord. | SQL normaliza los extremos y valida el apodo. Ambos puntajes usan −1 cuando no se ha jugado y el máximo debe cubrir el último resultado. Dart también rechaza perfiles incoherentes, claves repetidas y campos ausentes. |
| Alta | Un progreso con versión desconocida, edición futura o índices incompatibles podía sustituir una partida utilizable. | Se limita el JSON del tablero a un objeto de 4096 bytes. El disparador verifica el formato de las partidas versionadas, los campos de cada juego y su edición publicada. Un error revierte la escritura. Las filas antiguas se conservan. Las nuevas partidas de los juegos que usan `PartidaConAvance` requieren `version` igual a 1. Continúan admitiéndose la sopa y las claves heredadas con su formato propio. |
| Media | Dart normalizaba fechas imposibles y permitía horas o temperaturas fuera del intervalo de la base. | Se valida el día civil, la hora de 00 a 23, los minutos y la temperatura de −90 a 60 °C. El día de la observación corresponde a `America/Guayaquil`, con independencia de la zona horaria del cliente SQL. |

Las gotitas, las recompensas, los puntos, los precios de catálogo y los importes descontados son enteros. Los importes históricos desconocidos admiten `NULL`. El juego no tiene pagos en moneda real. Las marcas de tiempo usan `timestamptz` y la publicación del río se identifica mediante una fecha local.

### Comprobaciones y alcance

- El [diagnóstico de esquema](../../supabase/verificar_esquema.sql) contrasta las columnas y su nulabilidad, las claves, los índices, los disparadores, las vistas privadas y el acceso de los roles de cliente. Comprueba las firmas, los nombres de los parámetros y los retornos de las once funciones públicas autorizadas, incluida la función de compra para clientes anteriores.
- Las [pruebas de integridad](../../supabase/tests/integridad.sql) verifican el equipo de cada cuenta, la conservación de una partida tras rechazar otra incompatible, la cascada en datos ficticios y el límite de medianoche de Loja. Las comprobaciones de sopa, pasos del mapa, pagos y concurrencia siguen en la suite SQL.
- La [prueba de modelos](../../test/esquema_sql_test.dart) puede leer las respuestas generadas por [PostgreSQL temporal](../../supabase/tests/contrato_flutter.sql) con las opciones de la [guía de pruebas](../../supabase/FASE_3.md#verificación-local-en-windows). Se verifica la lectura del JSON de catálogo, perfil y liga. Este recorrido no incluye el transporte HTTP ni la renovación de una sesión de Supabase.

La verificación local aplicó las diez migraciones. Pasaron las comprobaciones de historial, integridad y las tres pruebas de concurrencia. Flutter completó 88 pruebas con la opción `CONTRATO_POSTGRES=true`. El analizador no encontró incidencias.

### Verificación pendiente en Supabase

1. Confirma el historial real y comprueba que el respaldo se restaura en una instancia de pruebas. Aplica solo los archivos pendientes hasta el noveno en el [orden documentado](../../supabase/FASE_3.md).
2. Ejecuta la [revisión de incompatibilidades](../../supabase/revisar_antes_de_10.sql) como administrador. Si aparecen recuentos positivos, conserva los datos y revisa cada caso antes de aplicar la siguiente migración.
3. Con cero filas de conflicto, aplica la [migración 10](../../supabase/migrations/202612190003_integridad_juego.sql) en la copia. Para el cliente actual continúa con la [fase 5](#fase-5) antes de ejecutar el diagnóstico actualizado. Las restricciones se validan dentro de la transacción. El disparador de partidas se aplica en escrituras nuevas y actualizaciones. No repara partidas guardadas anteriormente.
4. Con dos sesiones independientes de la aplicación, prueba registro, reanudación, compra, equipo, liga y recompensas repetidas. Confirma el aislamiento por usuario a través de Auth y PostgREST. Las funciones que solo reciben el resultado de la partida siguen sin poder demostrar cada jugada.

## Fase 5

La [migración 11](../../supabase/migrations/202612190004_operaciones_jugador.sql) añade las operaciones del jugador. Se aplicó en PostgreSQL temporal con datos ficticios. Instalarla no modifica perfiles ni borra partidas existentes.

### Qué puede hacer el jugador

| Datos | Crear y consultar | Actualizar | Borrado permitido |
| --- | --- | --- | --- |
| Perfil | El registro crea el perfil de la sesión. Se consulta con `alojario_player_state`. | En **Mi perfil** se puede modificar el apodo y confirmar el compañero por separado. | La interfaz no elimina cuentas ni perfiles. |
| Partidas | Se crean al registrar pasos y se recuperan al volver al juego. **Mi perfil → Partidas pendientes** consulta las que se pueden descartar. | Los guardados de una partida pasan por `alojario_save_checked_progress`. El mapa utiliza `alojario_save_exploration`. | **Borrar avance** requiere elegir una partida propia y confirmar el nombre del juego. Se excluyen logros acreditados y sopas completadas. |
| Inventario | El canje registra el artículo y su precio en la transacción de compra. | Tocar una prenda comprada permite equiparla o quitarla. Los cambios se guardan en el momento. | Quitar la prenda conserva su compra y permite volver a equiparla sin pagar. |
| Actividades, premios y liga | La finalización crea el logro una vez. El perfil muestra sus resultados y la liga calcula la clasificación. | Se puede mejorar el récord de trivia. El servidor gestiona el saldo. | El jugador no puede borrar el historial de recompensas. |
| Catálogo y observaciones del río | El juego lee las publicaciones disponibles. | La edición corresponde al responsable del contenido. | El cliente de juego carece de permisos de administración. |

### Confirmación y concurrencia

- Se corrige el riesgo de anunciar un cambio que el perfil recuperado no refleja. El [repositorio remoto](../../lib/features/jugador/data/repositories/supabase_jugador_repository.dart) comprueba el resultado de registro, apodo, mascota, actividad, compra y equipo antes de reemplazar la última lectura válida. Ante una confirmación incierta, se ofrece actualizar sin volver a cobrar.
- La edición utiliza el apodo anterior como condición de escritura. El listado de partidas devuelve identificadores y fechas de actualización sin descargar los tableros. El servidor comprueba la cuenta, la fecha original y el estado de la actividad bajo el bloqueo del perfil antes de descartar una fila. Una lectura obsoleta exige consultar de nuevo.
- En la [tienda](../../lib/features/premios/presentation/pages/tienda_gotitas.dart), **Listo** vuelve a la pantalla anterior. El antiguo botón solo mostraba un mensaje de guardado. El [perfil](../../lib/features/jugador/presentation/pages/perfil_jugador.dart) da acceso a [Partidas pendientes](../../lib/features/jugador/presentation/pages/partidas_pendientes.dart). La demostración conserva los cambios mediante el almacenamiento local y compara el contenido de la partida antes del descarte.
- Las pruebas con [dos sesiones SQL](../../supabase/tests/operaciones.sql), [operaciones concurrentes](../../supabase/tests/concurrencia.ps1) y [Flutter](../../test/operaciones_jugador_test.dart) cubren el aislamiento, los cambios simultáneos, la cancelación, las respuestas incompletas y la reapertura de la aplicación.

### Resultados locales

PostgreSQL 16.16 aplicó las once migraciones y pasó las comprobaciones de esquema, permisos, historial y cinco pruebas de concurrencia. En las dos nuevas, solo una de las dos ediciones simultáneas del mismo apodo y uno de los dos descartes de la misma partida tuvieron efecto. El analizador de Flutter terminó sin incidencias y pasaron 94 pruebas con `CONTRATO_POSTGRES=true`. La compilación web de distribución con parámetros locales incluyó las diez llamadas buscadas por el [verificador web](../../tool/verificar-catalogo-web.ps1), entre ellas las cinco de esta fase.

### Instalación y pruebas conectadas

En una copia de pruebas con las diez primeras migraciones ya aplicadas, aplica la undécima y sigue la [fase 6](05-seguridad-y-politicas-rls.md) antes de [verificar el esquema](../../supabase/verificar_esquema.sql). En una instancia nueva sigue el [orden completo](../../supabase/FASE_3.md). Mantén la comprobación de Supabase Auth y PostgREST con sesiones independientes antes de un despliegue. Usa partidas ficticias para comprobar que cancelar conserva la partida, que confirmar elimina solo la elegida y que no se alteran las compras ni las recompensas.

## Fase 12 · Gestión del catálogo del juego

Las trece migraciones siguen siendo suficientes. Para consultar un resumen sin datos personales, abre [resumen_administrativo.sql](../../supabase/resumen_administrativo.sql) en el editor SQL con acceso administrativo autorizado. La consulta no instala objetos ni concede permisos al cliente.

| Elemento | Fuente y verificación |
| --- | --- |
| Contenido educativo | `alojario_private.education` conserva la edición completa. Se usa la revisión más alta entre las ya publicadas. Antes de activar una edición en pruebas, comprueba que los identificadores de barrios tengan actividades compatibles y que los objetivos de la sopa coincidan con el catálogo. |
| Tienda | `alojario_private.accessories` contiene el precio vigente. Las adquisiciones anteriores conservan `player_inventory.price_paid` cuando está registrado. Revisa el precio desde **Actualizar tienda** y comprueba que una oferta antigua requiera confirmación nueva. |
| Fotos | Para cambiar la referencia de un barrio sigue la [guía de fotos](07-configuracion-y-ejecucion.md). El informe cuenta las referencias vigentes de `fotos_publicadas`. |
| Río de hoy | La presencia del reto diario se comprueba en `alojario_private.river_daily` con la fecha de Loja. La ausencia de una fila deja el indicador en falso. |
| Actividad | El informe cuenta filas de perfiles, actividades, inventario y avances guardados. Un avance guardado puede representar un paso de exploración. El total de perfiles no mide jugadores activos. |

La [prueba administrativa](../../supabase/tests/administracion.sql) forma parte de la [suite temporal](../../supabase/tests/probar-local.ps1). Se ejecuta en una transacción que revierte sus cambios. Los roles de cliente no tienen acceso al resumen administrativo. Consulta los [resultados y limitaciones](06-pruebas-y-resultados.md).
