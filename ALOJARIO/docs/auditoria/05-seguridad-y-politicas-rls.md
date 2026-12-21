# Fase 6 · Autenticación, autorización y políticas RLS

Guardianes del Agua de Loja usa sesiones anónimas de Supabase. El apodo identifica al jugador en pantalla y puede repetirse. Los datos pertenecen a la identidad de Auth. Con el [inicio anónimo de Supabase](https://supabase.com/docs/guides/auth/auth-anonymous), el jugador recibe el rol `authenticated`. El rol `anon` corresponde a peticiones sin sesión de usuario.

## Alcance del acceso

| Identidad | Operaciones del juego |
| --- | --- |
| Sin sesión | Mostrar el acceso y elegir **Jugar como invitado**. Las cuatro tablas del jugador y las funciones del juego están bloqueadas para `anon`. |
| Sesión activa sin perfil | Leer el catálogo publicado, acceder a la bienvenida y registrar apodo y compañero. La liga y las operaciones que requieren perfil esperan el registro. |
| Jugador con perfil | Leer sus filas, guardar partidas, editar su perfil, usar sus gotitas y consultar la clasificación agregada. |
| Administración de base de datos | Aplicar migraciones, publicar contenido y revisar incidencias fuera de Flutter. El cliente carece de credenciales administrativas. |

El juego no solicita correos ni contraseñas. Por ello no tiene formularios de verificación de correo ni recuperación de contraseña. No existe un mecanismo para recuperar un invitado perdido a partir del apodo. No se añadieron roles de aplicación ni campos que permitan al jugador modificar sus permisos.

## Fotos de los barrios

La [fase 7](07-configuracion-y-ejecucion.md) añade políticas de Storage. El rol `authenticated` solo puede leer fotos publicadas con una sesión vigente. La administración conserva la carga, publicación y retirada de imágenes. Los jugadores carecen de permisos de escritura en el bucket.

## Diagnóstico y cambios

| Gravedad | Riesgo observado | Corrección |
| --- | --- | --- |
| Alta | Tras un cambio de identidad podían quedar rutas y diálogos del jugador anterior. | [El acceso de la aplicación](../../lib/main.dart) reemplaza el navegador completo al bloquear la sesión. Se descarta el controlador y una nueva cuenta carga su propio perfil. |
| Alta | Una respuesta tardía o una acción en espera podía continuar tras perder la sesión. | El [origen de datos](../../lib/features/jugador/data/datasources/supabase_jugador_datasource.dart) comprueba la identidad y la generación de la sesión antes y después de cada solicitud. El controlador descarta las operaciones en cola cuando se cierra. |
| Alta | Una identidad por sí sola no acreditaba que la sesión siguiera registrada tras un cierre. | La [migración 12](../../supabase/migrations/202612190005_sesiones.sql) relaciona el identificador de sesión del JWT con la cuenta de Auth. Las políticas de lectura y las funciones públicas aplican esa comprobación. |
| Media | El inicio automático podía crear una cuenta vacía al faltar credenciales. No había una salida clara para un dispositivo compartido. | El primer acceso pide una acción explícita. **Mi perfil → Cerrar sesión** advierte que se pierde el acceso al invitado y permite cancelar. La salida afecta a la sesión local. Si el SDK no confirma el cierre se informa de ello. |
| Media | Una renovación fallida podía dejar la aplicación sin una ruta de recuperación. | El [controlador de sesión](../../lib/core/network/sesion_juego.dart) observa renovaciones, errores, cierre, cambio de cuenta y retorno al primer plano. Comparte la renovación entre solicitudes simultáneas y bloquea el contenido privado si no se puede validar. |

### Arranque, renovación y salida

El SDK conserva la sesión entre aperturas. El juego ignora los enlaces de autenticación entrantes porque el flujo actual no usa proveedores externos. Con una sesión restaurada se recuperan el catálogo y el perfil antes de mostrar el inicio. Una cuenta nueva pasa por el registro. Si faltan credenciales, la [pantalla de acceso](../../lib/features/onboarding/presentation/pages/acceso_juego.dart) espera la decisión de crear un invitado.

La aplicación escucha [los eventos de Auth y sus errores](https://supabase.com/docs/reference/dart/auth-onauthstatechange). Un error transitorio de red con una sesión vigente permite reintentar. Una sesión caducada requiere renovación. Si cambia el usuario, se retira la navegación anterior y se requiere validar la sesión disponible. Cerrar la aplicación normalmente conserva la sesión. Para compartir un equipo hay que considerar que [cerrar la sesión local](https://supabase.com/docs/reference/dart/auth-signout) de un invitado sin credencial vinculada impide volver a abrir ese perfil.

### Controles en PostgreSQL

- `player_profiles`, `player_activities`, `player_inventory` y `player_game_progress` conservan RLS y la condición de propietario por `auth.uid()`. La lectura directa del jugador requiere además `alojario_private.sesion_vigente()`.
- `alojario_player_state` conserva los permisos del invocador. Las otras quince funciones públicas autorizadas comprueban la sesión antes de llamar al código anterior, trasladado al esquema privado. Se preservan nombres, parámetros y resultados. El punto de entrada histórico `alojario_complete_activity_legacy` sigue bloqueado.
- El esquema privado continúa fuera del acceso de los clientes. La función de comprobación tiene permiso de ejecución para que RLS pueda invocarla, sin conceder al jugador lectura de `auth.sessions` ni acceso general al esquema. Los permisos de escritura sobre tablas siguen reservados al servidor.
- La [documentación sobre sesiones](https://supabase.com/docs/guides/auth/sessions) explica la relación entre `session_id` y `auth.sessions`. Supabase valida el JWT y su caducidad. El control adicional comprueba que la sesión permanece registrada para esa identidad. La retirada remota se detecta al recibir el evento o en la siguiente solicitud protegida. Una operación que ya terminó en el servidor conserva su efecto.

## Prueba en un proyecto aislado de Supabase

1. Comprueba el historial y el respaldo según la [guía de migraciones](../../supabase/FASE_3.md). El propietario de la migración necesita leer `auth.sessions.id` y `user_id`, y la instalación debe ofrecer `auth.jwt()` y `auth.uid()`. No concedas esa lectura a los roles cliente. Si se usan sesiones personalizadas sin `session_id`, revisa su compatibilidad antes de actualizar.
2. Con las primeras once migraciones aplicadas, ejecuta la duodécima en la copia de pruebas. A continuación, configura [Storage y la migración 13](07-configuracion-y-ejecucion.md). Comprueba el [diagnóstico de esquema y permisos](../../supabase/verificar_esquema.sql). Mantén expuesto solo el esquema público necesario para la aplicación. No ejecutes los archivos de datos ficticios del directorio de pruebas en una instancia alojada.
3. Activa el inicio anónimo y usa una clave publicable de pruebas. Con dos perfiles de navegador independientes, crea dos invitados ficticios con el mismo apodo. Verifica inventarios, partidas y logros separados. La liga solo debe mostrar puntajes y posición.
4. Reinicia la aplicación en el mismo navegador y comprueba la restauración del perfil y de una partida. Comprueba la renovación al volver del segundo plano, la interrupción de red y el reintento sin cambiar de jugador.
5. Con una cuenta de prueba desechable, cancela la salida y comprueba que conserva el perfil. Después confirma el cierre. Comprueba que Atrás no recupera el perfil ni los diálogos y que no se crea otro usuario hasta elegir **Jugar como invitado**.
6. Comprueba una revocación desde la administración del proyecto de pruebas. La siguiente consulta protegida debe retirar el acceso. Verifica permisos con peticiones de las dos sesiones de prueba. El editor SQL administrativo por sí solo no reproduce la identidad del jugador.

## Evidencia local

Se aplicaron las doce migraciones en PostgreSQL 16.16 temporal. Se verificó la denegación tras la revocación simulada en las cuatro tablas de jugador y las dieciséis funciones públicas autorizadas. Pasaron también las cinco pruebas de concurrencia. Flutter completó 102 pruebas con `CONTRATO_POSTGRES=true`, incluidas ocho pruebas de sesión. El analizador terminó sin incidencias. La compilación web de distribución con configuración de prueba y el verificador de las diez llamadas seleccionadas finalizaron correctamente.

Las [pruebas SQL](../../supabase/tests/sesiones.sql) usan roles, usuarios y sesiones ficticios dentro de un clúster efímero. Las [pruebas de Flutter](../../test/sesion_juego_test.dart) usan dobles del SDK y comprueban el ciclo de sesión y el descarte de navegación. No se han utilizado cuentas reales ni se han aplicado migraciones remotas. La integración con el servidor de Auth, PostgREST y el almacenamiento de sesión de cada plataforma sigue pendiente de una comprobación conectada.
