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
4. En una base de pruebas nueva, ejecuta las **siete migraciones completas** en el [orden documentado](supabase/FASE_3.md). Si ya hay datos, revisa el historial y el respaldo antes de aplicar únicamente las pendientes. Actualiza el cliente de trivia antes de activar la séptima.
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

**No compartas el archivo real:** está añadido a `.gitignore`.

Inicia el proyecto conectado:

```powershell
flutter run --dart-define-from-file=supabase_config.json
```

En el panel de Flutter/VS Code también puedes seleccionar el dispositivo Android. En modo Supabase se necesita Internet; si falla la autenticación o el SQL, la aplicación mostrará un error y no fingirá que guardó el progreso en la nube.

Para revisar las animaciones SIN configurar Supabase:

```powershell
flutter run -d chrome --dart-define=ALOJARIO_DEMO=true
```

Esto inicia **DEMO LOCAL** (no es un ensayo de conexión remota).

## 3. Cómo verificar que los datos se están guardando

1. Registra un **apodo ficticio** (por privacidad, no ingreses nombres reales de menores durante la práctica) y selecciona Goti.
2. En Supabase, abre **Table Editor → player_profiles**. Debe aparecer una fila con `display_name`, `mascot` y `user_id`.
3. Abre el primer nivel de **Juegos → Sopa de letras** y encuentra una palabra. Comprueba la lista `encontradas` en `player_game_progress` para `sopa_letras_nivel_1`.
4. Completa `AGUA`, `LOJA` y `RÍO`. En un perfil nuevo, el saldo debe aumentar **15** una sola vez. Busca `sopa_letras_nivel_1` con `reward_amount = 15` en `player_activities`.
5. Gana suficientes gotitas en otras actividades y compra un sombrero por 65. Comprueba `player_profiles.drop_balance` y `player_inventory.accessory_id`.
6. Cierra la aplicación y ábrela de nuevo CON LA MISMA sesión anónima. Se recuperan el compañero, las compras, las recompensas y la sopa de letras.
7. Repite un juego: el servidor no vuelve a conceder gotitas a esa misma cuenta por ese identificador.

**Nota:** Supabase SQL Editor usa permisos administrativos y puede ver todas las filas; las políticas RLS protegen las consultas ejecutadas desde la aplicación con el token de cada usuario.

## 4. Tablas: arquitectura de datos

| Tabla | Datos guardados |
|---|---|
| `player_profiles` | ID privado de Auth, apodo, mascota, saldo, estrellas, puntajes, última trivia, mejor trivia y accesorio equipado |
| `player_activities` | Identificador de misión/juego, recompensa otorgada, fecha de finalización |
| `player_inventory` | Accesorios comprados y cuándo se compraron |
| `player_game_progress` | Estado JSON limitado de partida: actualmente la lista de palabras encontradas en la sopa |
| `auth.users` | Identidad anónima gestionada por Supabase Auth, no por la aplicación |

Reglas clave: `UNIQUE (user_id,activity_id)` evita doble premio; `UNIQUE (user_id,accessory_id)` evita doble compra; saldo >= 0 y RPC de compra transaccional. `auth.uid()` en las políticas solo permite leer la información propia.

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
DOMINIO/CONTRATO → features/jugador/domain/repositories/jugador_cloud_actions.dart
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
- La liga continúa siendo demostrativa; las tablas no permiten consultar los apodos de otros niños.
- La sopa guarda cada palabra encontrada y recupera su color. El resto de juegos registra actividades completadas, no necesariamente cada toque intermedio.
- No se han creado cuentas de niños reales, ni hay consentimiento parental integrado. Para una publicación real hay que revisar permisos y obligaciones de privacidad infantil; para clase usa datos ficticios.
- Las pruebas SQL locales simulan la identidad de Supabase. Verifica también el inicio de sesión y las consultas desde Flutter en un proyecto de pruebas.

## 7. Problemas habituales

**`No se pudo conectar a la base de datos`**: verifica la URL, clave pública, conexión de Internet, RLS/funciones SQL y opción de inicio de sesión anónimo.

**`function public.alojario... does not exist`**. Comprueba el historial y las firmas de las RPC según la [guía de migraciones](supabase/FASE_3.md). Repetir una migración aplicada puede sobrescribir las reglas actuales.

**`permission denied`**: comprueba que el usuario inició sesión anónima y que el SQL concedió `execute` a `authenticated`.

**`flutter : El término no se reconoce`**: instala Flutter, la extensión oficial de VS Code y configura PATH. La aplicación no se puede compilar solo con el código Dart sin SDK.

**No aparece el perfil anterior al activar Supabase**: es normal. La versión previa usaba `SharedPreferences`. No existe migración automática del perfil local a una cuenta anónima remota.
