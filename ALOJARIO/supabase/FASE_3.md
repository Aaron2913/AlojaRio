# ALOJARIO · Fase 3 de Supabase

La [séptima migración](migrations/202612180001_consolidar_progreso_recompensas.sql) reemplaza las dos funciones de progreso y finalización en una transacción. Conserva los registros existentes. Las seis migraciones anteriores mantienen su contenido original.

## Verificación local en Windows

Desde la carpeta que contiene `pubspec.yaml`, con PowerShell 7.2 o superior y los binarios de PostgreSQL 16 instalados, ejecuta lo siguiente. Ajusta la ruta de PostgreSQL si corresponde.

```powershell
.\supabase\tests\probar-local.ps1 -PgBin 'C:\Program Files\PostgreSQL\16\bin'
flutter pub get
flutter test --no-pub --reporter expanded
flutter analyze --no-pub
flutter build web --no-pub --dart-define=ALOJARIO_DEMO=true
flutter run -d chrome --dart-define=ALOJARIO_DEMO=true
```

El script crea una instancia temporal en la interfaz local, simula los roles y la identidad de Supabase, aplica los seis archivos originales, carga un historial ficticio y aplica la corrección. Compara las cuatro tablas con copias previas. Comprueba permisos, aislamiento de dos jugadores, catálogo, orden de niveles, JSON, pagos, fallos transaccionales y tres casos con sesiones concurrentes. Al finalizar detiene y retira su instancia temporal. Los archivos de `tests` son exclusivos de esa instancia. Nunca ejecutes los datos de prueba en Supabase.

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

## Bases existentes y compatibilidad

1. Comprueba el historial de migraciones, las firmas de las funciones y las políticas instaladas. Si existen diferencias con los archivos originales, revísalas antes de continuar. Respalda la base y ensaya la restauración en otra instancia.
2. Usa primero el cliente Flutter actualizado. Los clientes antiguos que omiten `p_score` en la trivia por niveles recibirán un error tras la corrección. La versión 6 de la función acepta ese parámetro. La sopa por niveles necesita la versión 7 para guardar de nuevo.
3. En una copia aislada, aplica solo los archivos pendientes y en orden. Si ya se aplicaron los seis primeros, ejecuta únicamente el séptimo completo. Repetir el quinto intentaría renombrar otra vez la función. Mantén `alojario_private` fuera de los esquemas expuestos.
4. Con dos sesiones anónimas independientes, comprueba registro, aislamiento de lecturas, rechazo de escrituras directas, guardado de sopa al reabrir, puntajes, premios repetidos y una compra. Contrasta saldos, actividades, inventarios y partidas antes y después. El editor SQL con permisos administrativos no reproduce las restricciones del cliente.
5. Ante un error antes de confirmar la transacción, cancélala con `ROLLBACK`. Después de confirmar, detén el despliegue, contrasta la copia restaurada y prepara una corrección que preserve las operaciones posteriores. Evita restaurar sobre datos activos sin conciliarlos.

La prueba local ejercita PostgreSQL y las políticas con identidades simuladas. Queda pendiente la prueba con Supabase Auth, PostgREST y Flutter conectados. Cualquier aplicación en producción requiere autorización separada.

## Reglas que aplica la corrección

- `alojario_private.catalog` reúne 65 actividades, incluidos 45 niveles de nueve series. Ocho series corresponden a los juegos actuales y una conserva `trivia_clasica_nivel_1..5`. Los identificadores de guardado sin recompensa se distinguen mediante `reward IS NULL`.
- Los premios por nivel son 10, 15, 20, 25 y 30 gotitas. La sopa suma 5 a cada importe y Sauces Norte suma 10. Se requieren todos los niveles previos. La misión de La Tebaida exige los cuatro retos.
- Los pagos históricos de `limpiar_rio`, `memoria_parejas`, `mito_verdad`, `clasifica_residuos`, `crucigrama` y `sopa_letras` cuentan para el premio del primer nivel. Al completar ese nivel se registra el avance actual con importe cero si ya se pagó el anterior.
- La trivia progresiva admite desde 2 aciertos hasta 5, 6, 7, 8 o 10 según el nivel. La clásica `trivia_agua` admite 0 a 5 y permite mejorar el récord al repetirla.
- El progreso admite un objeto JSON de hasta 4096 bytes en su representación JSONB textual. La sopa por nivel comprueba las palabras y combina guardados tardíos. Para cobrar exige el tablero completo guardado con la clave del nivel. Un tablero histórico sin nivel se conserva y no acredita por sí solo un nivel actual.
- La identidad procede de `auth.uid()`. El usuario autenticado solo lee sus filas y escribe mediante las seis funciones públicas autorizadas. Se retira el acceso directo a la función antigua y al esquema interno. Los pagos y las compras bloquean la misma fila de perfil. El servidor valida requisitos y datos recibidos. En los juegos que solo comunican el resultado no puede reconstruir cada acción del jugador.

## Revisión de Sauces Norte

La migración no abona compensaciones automáticamente. Una actividad registrada con cero gotitas bajo reglas anteriores puede tener una secuencia incompleta. Para contar candidatas sin exponer identidades, un administrador puede consultar lo siguiente en el entorno autorizado.

```sql
select secuencia_completa, count(*) as actividades, sum(reward) as gotitas_posibles
from alojario_private.sauces_pendientes
group by secuencia_completa;
```

La secuencia completa es necesaria para compensar, pero por sí sola no confirma la legitimidad de una partida. Revisa cada historial y cualquier pago previo antes de autorizar un abono. La función administrativa `alojario_private.compensar_sauces(uuid, text)` actualiza el importe pendiente, el saldo, los puntos de liga y una estrella en la misma transacción. Una segunda llamada para el mismo abono devuelve cero. El cliente carece de acceso a esta función.
