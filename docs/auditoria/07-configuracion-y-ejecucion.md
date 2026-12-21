# Fase 7 · Fotos de los barrios en Supabase Storage

## Qué cambia en el juego

Las tres vistas de Exploración dependían de JPEG empaquetados. Para corregir esa dependencia, el [catálogo](../../supabase/migrations/202612190006_fotos_barrios.sql) entrega una ruta privada o `null` para cada barrio. La tabla `alojario_private.fotos_barrios` vincula el barrio con la ruta y el identificador del objeto de Storage. Publicar una nueva foto no cambia la revisión educativa que usa el progreso del mapa.

El [cliente](../../lib/features/explorar/data/fotos_barrios.dart) descarga por bloques con la sesión del jugador. Comprueba el límite, el inicio y el final del JPEG y el SHA-256 del archivo. La [vista](../../lib/features/explorar/presentation/widgets/foto_barrio.dart) muestra un icono de paisaje si falta la referencia y permite reintentar ante un error de red o de decodificación. Las historias siguen disponibles sin foto. El cliente conectado descarta rutas locales, URL externas y referencias de otro barrio.

Los JPEG originales siguen empaquetados para la demostración. No son archivos confidenciales. Los personajes, accesorios e ilustraciones son recursos del juego. El perfil usa un personaje y no admite la subida de fotos personales.

## Activación en una copia de pruebas

1. Revisa el respaldo y aplica las [migraciones hasta la 12](../../supabase/FASE_3.md). Actualiza Flutter con el cambio de catálogo. Los clientes anteriores esperan rutas locales.
2. En el panel de Storage revisa los buckets y políticas existentes. Crea un [bucket privado](https://supabase.com/docs/guides/storage/buckets/creating-buckets) llamado `alojario-barrios` con límite de **1 MiB** (1 048 576 bytes) y solo `image/jpeg`. Si el nombre está ocupado, revisa su uso antes de continuar. Evita reutilizar un bucket de otro módulo.
3. Ejecuta la [migración 13](../../supabase/migrations/202612190006_fotos_barrios.sql) antes de subir los archivos. Comprueba la configuración del bucket y que RLS esté activa en las tablas de objetos y buckets. El propietario de las funciones necesita poder leer los metadatos de Storage sin quedar sujeto a las políticas del jugador. Ejecuta la [verificación del esquema](../../supabase/verificar_esquema.sql).
4. En Windows, desde el directorio del proyecto, utiliza PowerShell 7.2 o posterior para preparar el lote.

```powershell
.\tool\preparar-fotos.ps1
```

El [preparador](../../tool/preparar-fotos.ps1) lee los JPEG de `assets/imagenes/barrios`, valida formato, tamaño y dimensiones de hasta 2048 × 2048 píxeles. Crea un directorio único en `build` con la carpeta `alojario-barrios` y el archivo `publicar.sql`. No envía archivos. Cada nombre contiene el identificador del barrio, un guion, el SHA-256 hexadecimal y la extensión `.jpg`.

5. Confirma el permiso de uso de cada foto. Desde el panel de administración, [sube los JPEG](https://supabase.com/docs/guides/storage/uploads/standard-uploads) directamente a la raíz del bucket. Conserva el nombre exacto, sin carpetas adicionales ni sobrescritura. Si ya existe la misma ruta, verifica el contenido antes de reutilizarla. El SQL queda fuera del bucket.
6. Revisa y ejecuta `publicar.sql` en el editor SQL de la misma copia. La transacción solo confirma el lote si cada barrio está publicado y cada objeto tiene la ruta, tamaño y MIME válidos. El servidor revisa los metadatos. Flutter contrasta los bytes con el nombre al descargarlos. Ante un fallo de la transacción, revisa las cargas pendientes antes de repetirla.
7. Arranca el [cliente conectado](../../SUPABASE_GUIA_DE_INSTALACION.md) y vuelve a cargar el catálogo. Comprueba las tarjetas de zona, la historia de un barrio y la tarjeta de misión de Sauces Norte. Con un jugador verifica el acceso a las fotos publicadas y la denegación de escrituras. Sin sesión verifica que no se leen. Prueba la pérdida de conexión durante una descarga y el reintento.

## Reemplazar, retirar y conciliar

Para una actualización prepara una carpeta con solo los JPEG modificados, nombrados por identificador de barrio, por ejemplo `jipiro.jpg`. Ejecuta `.\tool\preparar-fotos.ps1 -Origen .\mis-fotos` y repite la carga y publicación. Una ruta nueva evita mezclar versiones en caché. Comprueba la nueva foto antes de retirar la antigua. Para volver a la anterior, publica de nuevo su ruta mientras el objeto siga disponible.

La administración puede consultar las incidencias y el número de fotos visibles.

```sql
select * from alojario_private.revisar_fotos;
select count(*) from alojario_private.fotos_publicadas;
```

- **Sin publicar** incluye cargas en curso, cargas fallidas y versiones sustituidas. Comprueba que ya no hacen falta y que nadie está publicando ese lote antes de retirar objetos.
- **Referencia inactiva** indica un barrio retirado, metadatos inválidos, un objeto ausente o una identidad distinta. Comprueba la copia original y vuelve a publicar el archivo correcto. Para retirar intencionalmente la foto de un barrio vigente, ejecuta, por ejemplo, `select alojario_private.publicar_foto('jipiro', null);`.
- Elimina archivos únicamente a través del panel o la API de Storage. [Los metadatos y los archivos se almacenan por separado](https://supabase.com/docs/guides/storage/schema/design). No hay borrado automático. La carga de objetos y la transacción de publicación son operaciones independientes.

## Alcance de las pruebas

En PostgreSQL 16.16 se aplicaron las 13 migraciones y pasaron los contratos SQL y cinco casos de concurrencia. Flutter completó 108 pruebas con `CONTRATO_POSTGRES=true`. El análisis terminó sin incidencias y la compilación web de distribución con configuración local superó la comprobación del bucket y las diez llamadas seleccionadas. Se verificaron los nombres, hashes y referencias SQL de los 13 archivos preparados en Windows.

El [contrato SQL](../../supabase/tests/fotos.sql) usa objetos ficticios en PostgreSQL temporal, incluyendo políticas permisivas de otro módulo. Las [pruebas de fotos](../../test/fotos_barrios_test.dart) usan los 13 JPEG originales. Las [pruebas de sesión](../../test/sesion_juego_test.dart) usan el SDK de Supabase con HTTP simulado. Queda pendiente verificar el proyecto alojado, su configuración, la carga, la entrega de bytes y el acceso de extremo a extremo con Auth real.
