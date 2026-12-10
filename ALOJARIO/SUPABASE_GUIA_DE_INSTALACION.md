# ALOJARIO — Guía de Supabase para Windows / VS Code

## 0. Qué incluye esta entrega

Esta es una **implementación preparada para conectarse** a una cuenta Supabase del usuario, no una base de datos ya aprovisionada. No se incluyeron credenciales ni registros reales de niños.

- Flutter `supabase_flutter: ^2.18.3` (versión estable 2.x al momento de prepararla).
- Inicio de sesión **anónimo** para pruebas: `auth.uid()` identifica el dispositivo/sesión; el apodo NO se usa como identificador.
- Tablas privadas protegidas por Row Level Security (RLS).
- Lógica de saldo y compras en funciones SQL (RPC), no en botones Flutter.
- Progreso de palabras encontradas en `player_game_progress` y actividades completadas en `player_activities`.
- Sin parámetros de Supabase: **modo DEMO LOCAL** visible en el contador, para revisar la interfaz.
- Con URL + clave pública: modo SUPABASE. Los datos del perfil se consultan y guardan en PostgreSQL. `SharedPreferences` ya NO conserva el perfil en modo Supabase; la biblioteca Supabase sí guarda su sesión de autenticación en el dispositivo.

## 1. Crear el proyecto Supabase

1. Entra en https://supabase.com/dashboard e inicia sesión con tu cuenta.
2. Crea un proyecto de prueba. Conserva la contraseña de Postgres fuera del código Flutter.
3. Abre **SQL Editor → New query**.
4. Copia y ejecuta **todo** el contenido de `supabase/migrations/202612040001_alojario.sql`.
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
Copy-Item supabase_config.example.json supabase_config.json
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
flutter run
```

Esto inicia **DEMO LOCAL** (no es un ensayo de conexión remota).

## 3. Cómo verificar que los datos se están guardando

1. Registra un **apodo ficticio** (por privacidad, no ingreses nombres reales de menores durante la práctica) y selecciona Goti.
2. En Supabase, abre **Table Editor → player_profiles**. Debe aparecer una fila con `display_name`, `mascot` y `user_id`.
3. Abre **Juegos → Sopa de letras**, encuentra `AGUA` tocando las cuatro letras de la primera fila y pulsa COMPROBAR. En `player_game_progress` se guarda el array `encontradas`.
4. Encuentra `LOJA`, `RIO`, `SOL` y `TUGA`. Debe aumentar el saldo **20** una sola vez. `player_activities` contiene `sopa_letras` y el importe `20`.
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
- **El SDK de Flutter no está instalado en este entorno de generación.** Ejecuta `flutter analyze`, `flutter test` y pruebas en emulador antes de presentarlo como compilado.

## 7. Problemas habituales

**`No se pudo conectar a la base de datos`**: verifica la URL, clave pública, conexión de Internet, RLS/funciones SQL y opción de inicio de sesión anónimo.

**`function public.alojario... does not exist`**: ejecuta nuevamente el archivo SQL completo (no solamente la creación de tablas).

**`permission denied`**: comprueba que el usuario inició sesión anónima y que el SQL concedió `execute` a `authenticated`.

**`flutter : El término no se reconoce`**: instala Flutter, la extensión oficial de VS Code y configura PATH. La aplicación no se puede compilar solo con el código Dart sin SDK.

**No aparece el perfil anterior al activar Supabase**: es normal. La versión previa usaba `SharedPreferences`. No existe migración automática del perfil local a una cuenta anónima remota.
