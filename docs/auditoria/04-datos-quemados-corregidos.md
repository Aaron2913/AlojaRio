# Fase 2 · Datos de la aplicación y contenido educativo

Este informe describe el cliente de la fase 2. Para instalar la versión actual sigue el [orden de las trece migraciones](../../supabase/FASE_3.md), incluida la de [estado del jugador](03-base-de-datos.md).

La aplicación conectada obtiene su catálogo al recuperar la sesión. En una instalación nueva todavía sin perfil, el usuario anónimo ya puede leer la edición publicada. Solo un jugador con perfil puede consultar la liga. El cliente mantiene la última lectura válida en memoria y permite reintentar. Si no hay edición publicada, el arranque lo indica.

## Cambios respecto a la auditoría inicial

| Área | Antes | Comportamiento actual |
| --- | --- | --- |
| Liga, hallazgo 04 | Tres nombres de ejemplo y un puesto calculado con puntajes constantes. | `alojario_league()` devuelve únicamente los puntos propios, el puesto personal y hasta tres puntajes positivos distintos en orden descendente. Los empates comparten posición. Con cero puntos aún no hay puesto. |
| Tienda, hallazgo 06 | Precios en Dart y en la función de compra. | Las lecturas y el cobro consultan `alojario_private.accessories`. La RPC `alojario_purchase_at_price` comprueba el precio visto al confirmar y bloquea el artículo y el perfil durante la operación. Un cambio de precio exige una nueva confirmación. |
| Premios, hallazgo 06 | Vistas que anunciaban cantidades calculadas localmente. | `alojario_game_catalog()` consulta la misma vista privada que utiliza la RPC para acreditar actividades. Los mensajes de pago usan el importe devuelto por el servidor. |
| Río, hallazgo 07 | Clima pendiente y reto presentado como diario aunque era fijo. | `river_daily` permite publicar una observación y un reto para el día local de Loja. La tabla se crea vacía. La medición incluye hora y fuente. Si falta, se indica la ausencia. El reto general del catálogo conserva una etiqueta sin fecha. |
| Contenido, hallazgo 08 | Barrios, preguntas, niveles, tarjetas, pistas y misiones incrustados en las pantallas o en fuentes locales. | La primera edición de `education` reutiliza el material del proyecto. Incluye barrios, viaje histórico, La Tebaida, Sauces Norte, trivia, sopa, crucigramas, mitos, memoria, clasificación y limpieza. El mapa calcula sus cantidades con los barrios recibidos. |
| Viaje al pasado y sopa, hallazgos 11 y 13 | Aviso anterior a la escritura y dos criterios de desbloqueo diferentes. | La vista espera la confirmación y permite reintentar. La tarjeta de sopa usa el criterio del controlador. |

Los controles, las ilustraciones, los iconos permitidos y las reglas del motor siguen en Flutter. Desde la [fase 7](07-configuracion-y-ejecucion.md), el catálogo de Supabase entrega las rutas publicadas de las fotos de barrios. Solo la demostración usa las imágenes empaquetadas.

## Instalación en un entorno de pruebas

1. Revisa el historial y el respaldo según la [guía de migraciones](../../supabase/FASE_3.md). Si ya están las siete migraciones anteriores, aplica solo [202612190001_catalogo_y_liga.sql](../../supabase/migrations/202612190001_catalogo_y_liga.sql) completo en el editor SQL de la instancia de pruebas. En una instancia nueva aplica las ocho en orden.
2. Mantén `alojario_private` fuera de los esquemas expuestos. Las consultas de la app se realizan mediante funciones públicas con permisos de ejecución para el rol autenticado. La migración conserva la RPC de compra previa para clientes antiguos y mantiene los datos históricos.
3. Activa Auth anónimo y configura el cliente con la [guía de instalación](../../SUPABASE_GUIA_DE_INSTALACION.md). No uses una clave de servidor. La app necesita la octava migración para arrancar con Supabase.
4. Verifica con dos sesiones independientes el estado vacío, un empate, una compra tras cambiar el precio y la recuperación al reabrir el perfil. Prueba la recuperación de conexión con los botones de actualización del perfil, la liga, la tienda y el río.

## Gestión del contenido

- `education` almacena ediciones completas en JSONB con revisión creciente y fecha de publicación. El servidor elige la revisión mayor ya publicada. Para actualizar textos, parte de la última edición, conserva las claves, tipos y orden de las respuestas vinculadas a partidas, prueba la copia y publícala como nueva revisión. La app la leerá al recargar el perfil o reiniciarse.
- Las partidas del componente compartido registran `edicion` y `version`. Los datos previos sin edición se interpretan como edición 1. Un cambio incompatible de reglas, identificadores, orden, longitud de tableros o respuestas requiere migrar el estado y adaptar el cliente. La sopa conserva su propio contrato de progreso por palabras. El servidor comprueba que los objetivos publicados coincidan con los usados para otorgar el premio.
- `accessories` conserva los identificadores admitidos por el inventario y las ilustraciones. Los nombres, el orden y los precios se pueden administrar desde la base autorizada. No se permite que el jugador edite el catálogo.
- `river_daily` usa la fecha de `America/Guayaquil`. Se puede publicar un reto sin temperatura. Para una observación se requieren temperatura, instante y fuente. No se instaló un proveedor meteorológico automático.
- La demostración explícita conserva el juego sin conexión en desarrollo y muestra solo los puntos propios. Su copia educativa se comprueba frente al contenido inicial en SQL. No es un mecanismo de recuperación ante fallos de Supabase. En compilaciones de distribución se deshabilita la demostración.

## Verificación local

El analizador terminó sin incidencias y pasaron las 79 pruebas Flutter, incluidas cinco nuevas. En PostgreSQL 16.16 se aplicaron las ocho migraciones temporales y pasaron las comprobaciones de permisos, historial, contenido, liga, precios, información diaria y concurrencia. Las mediciones y perfiles de prueba solo existen en la instancia temporal.

Desde la carpeta con `pubspec.yaml` se ejecutan los comandos siguientes.

```powershell
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
.\supabase\tests\probar-local.ps1 -PgBin 'C:\Program Files\PostgreSQL\16\bin'
```

La compilación web de distribución sin parámetros eliminó también el código de conexión. Se repitió con parámetros locales de prueba, sin iniciar sesión. El [verificador web](../../tool/verificar-catalogo-web.ps1) encontró las tres RPC nuevas en el JavaScript y descartó cinco textos representativos del contenido local y el podio anterior. Es una comprobación estática de la compilación. Esta salida de prueba carece de credenciales válidas y no debe publicarse.

```powershell
flutter build web --release --no-pub --no-wasm-dry-run --output=build/web-prueba-catalogo --dart-define=SUPABASE_URL=http://127.0.0.1:54321 --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_prueba_local
.\tool\verificar-catalogo-web.ps1 -Directorio build/web-prueba-catalogo
```

Las [pruebas Flutter del catálogo](../../test/catalogo_liga_test.dart) utilizan respuestas de prueba y la edición extraída de la migración. Las [pruebas SQL](../../supabase/tests/catalogo.sql) se ejecutan exclusivamente en PostgreSQL temporal. No se aplicaron migraciones a una base alojada. Quedan pendientes la comprobación con Auth y PostgREST reales y la validación independiente de los resultados competitivos señalada en el hallazgo 05.
