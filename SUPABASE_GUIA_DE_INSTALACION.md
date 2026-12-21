# ALOJARIO — Guía de Supabase para Windows / VS Code

## 0. Qué incluye esta entrega

Esta es una **implementación preparada para conectarse** a una cuenta Supabase del usuario, no una base de datos ya aprovisionada. No se incluyeron credenciales ni registros reales de niños.

- Flutter `supabase_flutter: ^2.18.3` (versión estable 2.x al momento de prepararla).
- Inicio de sesión **anónimo** para pruebas: `auth.uid()` identifica el dispositivo/sesión; el apodo NO se usa como identificador.
- Tablas privadas protegidas por Row Level Security (RLS).
- Lógica de saldo y compras en funciones SQL (RPC), no en botones Flutter.
- Progreso de palabras encontradas en `player_game_progress` y actividades completadas en `player_activities`.
- Para revisar la interfaz sin Supabase, activa **DEMO LOCAL** con `--dart-define=ALOJARIO_DEMO=true`.
- Con URL + clave pública: modo SUPABASE. Los datos del perfil se consultan y guardan en PostgreSQL. `SharedPreferences` ya NO conserva el perfil en modo Supabase; la biblioteca Supabase sí guarda su sesión de autenticación en el dispositivo.

## 1. Crear el proyecto Supabase

1. Entra en https://supabase.com/dashboard e inicia sesión con tu cuenta.
2. Crea un proyecto de prueba. Conserva la contraseña de Postgres fuera del código Flutter.
3. Abre **SQL Editor → New query**.
4. En una base de pruebas nueva, ejecuta las **trece migraciones completas** en el [orden documentado](supabase/FASE_3.md). Si ya hay datos, revisa el historial y el respaldo antes de aplicar únicamente las pendientes. Entre la novena y la décima, realiza la [revisión previa](supabase/revisar_antes_de_10.sql). Si devuelve filas, detén la actualización y revisa las incompatibilidades. Antes de la migración 13, configura el [bucket privado de fotos](docs/auditoria/07-configuracion-y-ejecucion.md). Tras aplicarla, [comprueba el esquema](supabase/verificar_esquema.sql).
5. En **Authentication → Providers / Sign In → Anonymous**, activa el inicio de sesión anónimo (la ubicación exacta puede cambiar según el panel).
6. En **Project Settings / Connect / API** copia solamente **Project URL** y la **publishable key** (o clave pública/anon de desarrollo).

**Nunca** pongas `service_role`, `sb_secret_...` ni la contraseña de Postgres en `lib/`, `pubspec.yaml`, GitHub ni archivos enviados al dispositivo.

## 2. Configurar el proyecto Flutter

Desde la carpeta donde está `pubspec.yaml`:

```powershell
flutter --version
flutter doctor
flutter pub get
```

Copia el archivo de ejemplo:

```powershell
if (-not (Test-Path -LiteralPath supabase_config.json)) {
    Copy-Item -LiteralPath supabase_config.example.json -Destination supabase_config.json
}
```

Abre `supabase_config.json` y modifica los valores:

```json
{
  "SUPABASE_URL": "https://tu-ref.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_tu_clave_publica"
}
```

Guarda el archivo junto a `pubspec.yaml`. El `.gitignore` de esta carpeta solo protege esa ubicación. Revisa los valores antes de compilar. El filtro de arranque reconoce el formato publicable y admite por compatibilidad las claves JWT con rol `anon`. El filtro no impide que una clave introducida por error quede incluida en el binario.

Inicia el proyecto conectado:

```powershell
flutter run --dart-define-from-file=supabase_config.json
```

En el panel de Flutter/VS Code también puedes seleccionar el dispositivo Android. En modo Supabase se necesita Internet; si falla la autenticación o el SQL, la aplicación mostrará un error y no fingirá que guardó el progreso en la nube.

Para revisar las animaciones SIN configurar Supabase:

```powershell
flutter run -d chrome --dart-define=ALOJARIO_DEMO=true
```

Esto inicia **DEMO LOCAL** en desarrollo. Las compilaciones de distribución requieren Supabase.

## 3. Cómo verificar que los datos se están guardando

1. Si no hay una sesión guardada, elige **Jugar como invitado**. Registra un **apodo ficticio** (por privacidad, no ingreses nombres reales de menores durante la práctica) y selecciona Goti.
2. En Supabase, abre **Table Editor → player_profiles**. Debe aparecer una fila con `display_name`, `mascot` y `user_id`.
3. Abre el primer nivel de **Juegos → Sopa de letras** y encuentra una palabra. Comprueba la lista `encontradas` en `player_game_progress` para `sopa_letras_nivel_1`.
4. Completa `AGUA`, `LOJA` y `RÍO`. En un perfil nuevo, el saldo debe aumentar **15** una sola vez. Busca `sopa_letras_nivel_1` con `reward_amount = 15` en `player_activities`.
5. Gana suficientes gotitas en otras actividades y compra un sombrero al precio publicado. Comprueba el saldo y que `player_inventory.price_paid` coincida con la cantidad descontada.
6. Descubre un elemento en La Tebaida y avanza una escena en Jipiro. Cierra la aplicación y ábrela de nuevo con la misma sesión anónima. Comprueba el compañero, las compras, las recompensas, la sopa de letras y los dos avances del mapa.
7. Completa un nivel de trivia y repítelo con más aciertos. Debe mejorar `player_activities.best_score` sin volver a cobrar gotitas.
8. Edita el apodo y retira una prenda. Reinicia y comprueba que la mascota, el saldo y las compras se mantienen. Desde el perfil, cancela primero el descarte de una partida de prueba. Después confírmalo y comprueba que el resto se conserva.
9. Con un invitado de prueba desechable, revisa el cierre y la recuperación según la [guía de autenticación](docs/auditoria/05-seguridad-y-politicas-rls.md). Cerrar la sesión impide volver a entrar a ese perfil anónimo.

**Nota:** Supabase SQL Editor usa permisos administrativos y puede ver todas las filas; las políticas RLS protegen las consultas ejecutadas desde la aplicación con el token de cada usuario.

## 4. Tablas: arquitectura de datos

| Tabla | Datos guardados |
|---|---|
| `player_profiles` | ID privado de Auth, apodo, mascota, saldo, estrellas, puntajes, última trivia, mejor trivia y accesorio equipado |
| `player_activities` | Actividad finalizada, premio, fecha y mejor puntaje conocido de cada nivel de trivia |
| `player_inventory` | Accesorios, fecha de compra y precio pagado cuando se conoce |
| `player_game_progress` | Estado JSON por juego, nivel o actividad del mapa |
| `alojario_private.catalog` | Identificadores, requisitos y recompensas |
| `alojario_private.education` | Ediciones del material educativo y fecha de publicación |
| `alojario_private.accessories` | Nombres, orden y precios de los accesorios |
| `alojario_private.river_daily` | Reto y observación opcionales para el día de Loja |
| `auth.users` | Identidad anónima gestionada por Supabase Auth, no por la aplicación |

Las restricciones únicas por jugador y actividad o accesorio evitan premios y compras duplicados. La compra se procesa dentro de una transacción. La función `alojario_player_state()` consulta el perfil y sus registros en una sola lectura con las políticas de acceso del usuario. Consulta el [detalle de persistencia](docs/auditoria/03-base-de-datos.md).

## 5. Arquitectura del código

```text
PRESENTACIÓN → features/minijuegos/presentation/pages/sopa_letras.dart
      (StatefulWidget, setState, AnimatedContainer, AnimatedScale)
    ↓
DOMINIO → features/minijuegos/domain/{entities,usecases}
      (PalabraOculta, ValidarTrayectoLetras)
    ↓
PRESENTACIÓN/ESTADO → features/jugador/presentation/state/jugador_controller.dart
      (ChangeNotifier, Future, async/await)
    ↓
DOMINIO/CONTRATO → features/jugador/domain/repositories/jugador_repository.dart
    ↓
DATA/REPOSITORY → features/jugador/data/repositories/supabase_jugador_repository.dart
    ↓
DATA/DATASOURCE → features/jugador/data/datasources/supabase_jugador_datasource.dart
    ↓
POSTGRES → tablas / RPC / RLS
```

La interfaz conserva `StatefulWidget`, `setState` y navegación. Las llamadas a una base de datos requieren comprender adicionalmente `Future` y `async/await`. Las reglas de negocio de gotitas y precios se verifican en funciones PostgreSQL.

## 6. Límites del prototipo

- Cada sesión anónima representa un jugador. **Dos personas pueden usar el mismo apodo** porque se diferencian por `user_id`. No hay selector de múltiples perfiles en un mismo teléfono.
- Si se pierde la sesión anónima al desinstalar la app, no existe una forma de recuperar esa cuenta sin haberla vinculado antes a una credencial recuperable.
- La base de datos valida precios, permisos y recompensas únicas, pero **no comprueba de manera independiente que el niño haya resuelto físicamente todos los retos**. Para evitar trampas de forma robusta haría falta verificación del juego en el servidor.
- La liga muestra tres puntajes distintos como máximo y la posición personal. Los empates comparten puesto. La RPC no devuelve identidades de otros jugadores.
- La sopa guarda cada palabra encontrada y recupera su color. El mapa conserva elementos encontrados y escenas ya leídas hasta completar la actividad. Los efectos visuales y los toques que todavía esperan confirmación pueden perderse al cerrar.
- No se han creado cuentas de niños reales, ni hay consentimiento parental integrado. Para una publicación real hay que revisar permisos y obligaciones de privacidad infantil; para clase usa datos ficticios.
- Las pruebas SQL locales simulan la identidad de Supabase. Verifica también el inicio de sesión y las consultas desde Flutter en un proyecto de pruebas.

## 7. Problemas habituales

**`No se pudo conectar a la base de datos`**: verifica la URL, clave pública, conexión de Internet, RLS/funciones SQL y opción de inicio de sesión anónimo.

**`function public.alojario... does not exist`**. Comprueba el historial y las firmas de las RPC según la [guía de migraciones](supabase/FASE_3.md). Repetir una migración aplicada puede sobrescribir las reglas actuales.

**`permission denied`**: comprueba que el usuario inició sesión anónima y que el SQL concedió `execute` a `authenticated`.

**`flutter : El término no se reconoce`**: instala Flutter, la extensión oficial de VS Code y configura PATH. La aplicación no se puede compilar solo con el código Dart sin SDK.

**No aparece el perfil anterior al activar Supabase**: es normal. La versión previa usaba `SharedPreferences`. No existe migración automática del perfil local a una cuenta anónima remota.
