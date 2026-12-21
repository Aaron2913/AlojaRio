# ALOJARIO · Migraciones de Supabase y pruebas locales

La [séptima migración](migrations/202612180001_consolidar_progreso_recompensas.sql) reemplaza las dos funciones de progreso y finalización en una transacción. Conserva los registros existentes. Las seis migraciones anteriores mantienen su contenido original.

## Verificación local en Windows

Desde la carpeta que contiene `pubspec.yaml`, con PowerShell 7.2 o superior y los binarios de PostgreSQL 16 instalados, ejecuta lo siguiente. Ajusta la ruta de PostgreSQL si corresponde.

```powershell
.\supabase\tests\probar-local.ps1 -PgBin 'C:\Program Files\PostgreSQL\16\bin' -ExportarContrato
flutter pub get
flutter test --no-pub --reporter expanded --dart-define=CONTRATO_POSTGRES=true
flutter analyze --no-pub
flutter run -d chrome --dart-define=ALOJARIO_DEMO=true
```

El script crea una instancia temporal local, simula los roles y la identidad de Supabase, aplica los seis archivos originales, carga un historial ficticio y aplica las migraciones 7 a 13. Simula los metadatos de Storage y verifica publicación, sustitución y lectura de las fotos con RLS. La opción `-ExportarContrato` guarda respuestas sintéticas de las funciones de catálogo, perfil y liga en `build/contrato-postgres.json` para probar los modelos de Flutter. Compara las cuatro tablas con copias previas. Comprueba permisos, aislamiento de dos jugadores, catálogo, pasos del mapa, récords, precios históricos, orden de niveles, JSON, pagos, fallos transaccionales y cinco casos con sesiones concurrentes. Al finalizar detiene y retira su instancia temporal. Los archivos de `tests` son exclusivos de esa instancia. Nunca ejecutes los datos de prueba en Supabase.

La DEMO usa almacenamiento local. Para verificar la conexión real sigue la [guía de instalación](../SUPABASE_GUIA_DE_INSTALACION.md) en un proyecto de pruebas. Usa únicamente la URL y la clave pública de ese proyecto.

## Orden de aplicación en una base de pruebas nueva

| Orden | Archivo | Función |
| --- | --- | --- |
| 1 | [202612040001](migrations/202612040001_alojario.sql) | Crea perfiles, actividades, inventario, partidas, políticas de lectura y funciones iniciales. |
| 2 | [202612040002](migrations/202612040002_accesorios_combinados.sql) | Permite combinar accesorios y serializa las compras por perfil. |
| 3 | [202612100001](migrations/202612100001_sopa_niveles_persistentes.sql) | Añade partidas y premios de la sopa por nivel. |
| 4 | [202612100002](migrations/202612100002_cambiar_mascota.sql) | Introduce el cambio de mascota. |
| 5 | [202612100003](migrations/202612100003_sauces_norte.sql) | Renombra la función anterior y añade Sauces Norte. |
| 6 | [202612100004](migrations/202612100004_niveles_progressivos.sql) | Añade niveles progresivos y sustituye las funciones compartidas. |
| 7 | [202612180001](migrations/202612180001_consolidar_progreso_recompensas.sql) | Consolida el catálogo, los requisitos, los permisos y las validaciones. |
| 8 | [202612190001](migrations/202612190001_catalogo_y_liga.sql) | Publica contenido educativo, recompensas, tienda, información del río y liga anónima. Comprueba el precio antes del cobro. |
| 9 | [202612190002](migrations/202612190002_estado_jugador.sql) | Consulta el estado del jugador, guarda los avances del mapa, los récords de trivia y el precio pagado en compras nuevas. |
| 10 | [202612190003](migrations/202612190003_integridad_juego.sql) | Vincula el equipo al inventario y el inventario al catálogo. Valida apodos, puntajes y partidas. |
| 11 | [202612190004](migrations/202612190004_operaciones_jugador.sql) | Edición de apodo, retirada de equipo, confirmación de guardados y descarte individual de partidas pendientes. |
| 12 | [202612190005](migrations/202612190005_sesiones.sql) | Comprueba la sesión de Auth y la identidad del jugador en las cuatro políticas de lectura y las funciones de la API. |
| 13 | [202612190006](migrations/202612190006_fotos_barrios.sql) | Publica las fotos del catálogo y protege su acceso en Storage. Requiere el bucket privado preparado antes de aplicar. |

## Bases existentes y compatibilidad

1. Comprueba el historial de migraciones, las firmas de las funciones y las políticas instaladas. Si existen diferencias con los archivos originales, revísalas antes de continuar. Respalda la base y ensaya la restauración en otra instancia.
2. Los clientes antiguos que omiten `p_score` en la trivia por niveles requieren actualización al pasar a la séptima migración. Coordina la actualización con el servicio. El cliente actual usa las funciones de la novena migración. La décima añade controles de integridad. La undécima incorpora las operaciones del jugador y la duodécima verifica las sesiones en PostgreSQL.
3. En una copia aislada, aplica solo los archivos pendientes y en orden. Con doce aplicados falta el archivo 13. Mantén `alojario_private` fuera de los esquemas expuestos.
   - Después del noveno ejecuta la [revisión previa](revisar_antes_de_10.sql) con acceso administrativo. Si devuelve filas, detén la actualización y revisa los datos afectados antes de proponer una corrección. Conserva el historial.
   - Si devuelve cero filas, ejecuta la [migración 10](migrations/202612190003_integridad_juego.sql) completa en la copia. Puede bloquear escrituras mientras comprueba las relaciones y crea el índice. Planifica la ventana según el tamaño de las tablas.
   - Aplica la [migración 11](migrations/202612190004_operaciones_jugador.sql). Antes de la [migración 12](migrations/202612190005_sesiones.sql) confirma que el propietario de las funciones tiene acceso a los identificadores de sesión de Auth y que el JWT del proyecto incluye `session_id`. Las sesiones sin ese campo quedarán bloqueadas.
   - Antes de aplicar la [migración 13](migrations/202612190006_fotos_barrios.sql), configura el [bucket privado de fotos](../docs/auditoria/07-configuracion-y-ejecucion.md). Actualiza el cliente junto con el catálogo. Las versiones antiguas esperan rutas locales y pueden rechazar el nuevo formato.
   - Tras la migración 13 ejecuta la [verificación de esquema](verificar_esquema.sql) con acceso administrativo. Comprueba también la [guía de autenticación y RLS](../docs/auditoria/05-seguridad-y-politicas-rls.md).
4. Con dos sesiones anónimas independientes, comprueba registro, aislamiento de lecturas, rechazo de escrituras directas, guardado de sopa al reabrir, puntajes, premios repetidos y una compra. Contrasta saldos, actividades, inventarios y partidas antes y después. El editor SQL con permisos administrativos no reproduce las restricciones del cliente.
5. Ante un error antes de confirmar la transacción, cancélala con `ROLLBACK`. Después de confirmar, detén el despliegue, contrasta la copia restaurada y prepara una corrección que preserve las operaciones posteriores. Evita restaurar sobre datos activos sin conciliarlos.

La prueba local ejercita PostgreSQL y las políticas con identidades simuladas. Queda pendiente la prueba con Supabase Auth, Storage, PostgREST y Flutter conectados. Cualquier aplicación en producción requiere autorización separada.

## Reglas que aplica la corrección

- `alojario_private.catalog` reúne 65 actividades, incluidos 45 niveles de nueve series. Ocho series corresponden a los juegos actuales y una conserva `trivia_clasica_nivel_1..5`. Los identificadores de guardado sin recompensa se distinguen mediante `reward IS NULL`.
- Los premios por nivel son 10, 15, 20, 25 y 30 gotitas. La sopa suma 5 a cada importe y Sauces Norte suma 10. Se requieren todos los niveles previos. La misión de La Tebaida exige los cuatro retos.
- Los pagos históricos de `limpiar_rio`, `memoria_parejas`, `mito_verdad`, `clasifica_residuos`, `crucigrama` y `sopa_letras` cuentan para el premio del primer nivel. Al completar ese nivel se registra el avance actual con importe cero si ya se pagó el anterior.
- La trivia progresiva admite desde 2 aciertos hasta 5, 6, 7, 8 o 10 según el nivel. La clásica `trivia_agua` admite 0 a 5 y permite mejorar el récord al repetirla.
- El progreso admite un objeto JSON de hasta 4096 bytes en su representación JSONB textual. La sopa por nivel comprueba las palabras y combina guardados tardíos. Para cobrar exige el tablero completo guardado con la clave del nivel. Un tablero histórico sin nivel se conserva y no acredita por sí solo un nivel actual.
- La identidad procede de `auth.uid()`. El usuario autenticado solo lee sus filas y escribe mediante las funciones públicas autorizadas. Se retira el acceso directo a la función antigua y al esquema interno. Los pagos y las compras bloquean la misma fila de perfil. El servidor valida requisitos y datos recibidos. En los juegos que solo comunican el resultado no puede reconstruir cada acción del jugador.
- La [novena migración](../docs/auditoria/03-base-de-datos.md) expone `alojario_player_state()` y `alojario_save_exploration(text, int, int)`. Las compras y actividades previas conservan sus valores desconocidos como `NULL`.

## Revisión de Sauces Norte

La migración no abona compensaciones automáticamente. Una actividad registrada con cero gotitas bajo reglas anteriores puede tener una secuencia incompleta. Para contar candidatas sin exponer identidades, un administrador puede consultar lo siguiente en el entorno autorizado.

```sql
select secuencia_completa, count(*) as actividades, sum(reward) as gotitas_posibles
from alojario_private.sauces_pendientes
group by secuencia_completa;
```

La secuencia completa es necesaria para compensar, pero por sí sola no confirma la legitimidad de una partida. Revisa cada historial y cualquier pago previo antes de autorizar un abono. La función administrativa `alojario_private.compensar_sauces(uuid, text)` actualiza el importe pendiente, el saldo, los puntos de liga y una estrella en la misma transacción. Una segunda llamada para el mismo abono devuelve cero. El cliente carece de acceso a esta función.
