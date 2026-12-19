<<<<<<< HEAD
# ALOJARIO — Guía de instalación y ejecución

Aplicación educativa desarrollada con **Flutter y Dart**, organizada por
funcionalidades mediante **Clean Architecture** y conectada a
**Supabase** para almacenar perfiles, actividades, recompensas,
inventario y progreso de los juegos.

Esta guía explica cómo preparar el entorno desde cero y ejecutar
ALOJARIO en otra computadora con Windows. También incluye las
indicaciones para Android y Chrome.

> **Importante:** esta guía corresponde a la estructura y configuración
> del proyecto ALOJARIO disponible en esta entrega. Si posteriormente se
> agregan dependencias, tablas o migraciones, actualiza este documento
> para que coincida con el código definitivo.

------------------------------------------------------------------------

## 1. Requisitos previos

### Hardware recomendado

- Computadora con Windows 10 u 11 de 64 bits.
- Memoria RAM recomendada: 8 GB o más.
- Espacio libre: al menos 10 GB para Flutter, Android Studio, SDK y
  emuladores.
- Conexión a Internet para descargar dependencias y utilizar Supabase.

### Software necesario

| Herramienta                | Uso                                                     |
|----------------------------|---------------------------------------------------------|
| Flutter SDK                | Compilar y ejecutar la aplicación.                      |
| Dart SDK                   | Lenguaje de programación. Se instala junto con Flutter. |
| Visual Studio Code         | Editor de código recomendado.                           |
| Extensiones Flutter y Dart | Desarrollo y depuración desde VS Code.                  |
| Android Studio             | Instalar Android SDK y crear emuladores.                |
| Google Chrome              | Ejecutar la versión web.                                |
| Git                        | Descargar el repositorio y controlar versiones.         |

**Versión de Dart:** el `pubspec.yaml` del proyecto declara
`>=3.8.0 <4.0.0`. Instala una versión estable de Flutter que incluya
Dart 3.8 o superior y sea compatible con los archivos Gradle del
proyecto.

**No es necesario instalar Dart por separado**, porque viene incluido en
Flutter.

------------------------------------------------------------------------

## 2. Instalar Flutter en Windows

1.  Abre la documentación oficial:
    <https://docs.flutter.dev/get-started/install/windows>.

2.  Descarga el Flutter SDK para Windows.

3.  Descomprime el SDK en una ruta sencilla, por ejemplo:

    ``` text
    C:\src\flutter
    ```

    Evita instalarlo dentro de `Program Files`, OneDrive o una ruta con
    permisos restringidos.

4.  Agrega la siguiente ruta a la variable de entorno `Path` de Windows:

    ``` text
    C:\src\flutter\bin
    ```

5.  Cierra y vuelve a abrir PowerShell o la terminal de VS Code.

6.  Comprueba la instalación:

    ``` powershell
    flutter --version
    dart --version
    flutter doctor -v
    ```

Si Windows indica que `flutter` no se reconoce, revisa que
`C:\src\flutter\bin` esté agregado correctamente al `Path`.

Documentación oficial: <https://docs.flutter.dev/get-started/install>.

------------------------------------------------------------------------

## 3. Instalar Android Studio y configurar Android SDK

Android Studio se utiliza para instalar las herramientas necesarias para
ejecutar ALOJARIO en un emulador o dispositivo Android.

1.  Descarga Android Studio: <https://developer.android.com/studio>.

2.  Instálalo y abre el programa.

3.  En el asistente inicial, instala Android SDK.

4.  En **SDK Manager**, verifica que estén instalados:

    - Android SDK Platform.
    - Android SDK Build-Tools.
    - Android SDK Command-line Tools.
    - Android SDK Platform-Tools.
    - Android Emulator.

5.  En **Device Manager**, crea un dispositivo virtual Android si no
    dispones de un teléfono físico.

6.  Abre PowerShell y acepta las licencias:

    ``` powershell
    flutter doctor --android-licenses
    ```

    Acepta las licencias solicitadas.

7.  Comprueba nuevamente:

    ``` powershell
    flutter doctor -v
    ```

### Java / JDK

El proyecto utiliza configuración Gradle para Android y compilación Java
17. Android Studio incluye un entorno Java propio (JBR). Utiliza el JDK
compatible que administra Android Studio o configura un JDK 17 o
superior compatible con la versión de Android Gradle Plugin del
proyecto.

No instales varias versiones de Java sin necesidad. Si aparece un error
de Gradle relacionado con Java, comprueba qué JDK está utilizando
Android Studio y Flutter.

Documentación:
<https://docs.flutter.dev/platform-integration/android/install-android>.

------------------------------------------------------------------------

## 4. Instalar Visual Studio Code

1.  Descarga VS Code: <https://code.visualstudio.com/>.

2.  Instálalo.

3.  Abre la sección **Extensions**.

4.  Instala estas extensiones:

    - **Flutter**, de Dart Code.
    - **Dart**, de Dart Code.

5.  Reinicia VS Code.

6.  Comprueba que Flutter esté disponible en la terminal integrada:

    ``` powershell
    flutter doctor
    ```

> Visual Studio Code es el editor. Para compilar aplicaciones Windows de
> escritorio se requiere además Visual Studio con la carga de trabajo
> **Desktop development with C++**. Esto no es necesario para ejecutar
> ALOJARIO en Chrome o Android.

------------------------------------------------------------------------

## 5. Descargar o clonar el proyecto

### Opción A: clonar desde GitHub

Si el equipo dispone de acceso al repositorio:

``` powershell
git clone URL_DEL_REPOSITORIO
cd alojario
```

Reemplaza `URL_DEL_REPOSITORIO` por la dirección real del repositorio.
No se incluye una URL porque debe utilizarse la del repositorio oficial
del equipo.

### Opción B: utilizar un archivo ZIP

1.  Recibe el ZIP del proyecto.

2.  Descomprímelo en una ruta sencilla, por ejemplo:

    ``` text
    C:\Proyectos\alojario
    ```

3.  Abre VS Code.

4.  Selecciona **File → Open Folder**.

5.  Abre la carpeta que contiene directamente el archivo `pubspec.yaml`.

La estructura correcta debe verse aproximadamente así:

``` text
alojario/
├── android/
├── assets/
├── lib/
├── supabase/
├── test/
├── web/
├── pubspec.yaml
├── analysis_options.yaml
├── supabase_config.example.json
└── README.md
```

No abras solamente la carpeta `lib`; debes abrir la raíz del proyecto.

------------------------------------------------------------------------

## 6. Instalar las dependencias de Flutter

Desde la terminal de VS Code, verifica que estés en la carpeta donde se
encuentra `pubspec.yaml`:

``` powershell
Get-Location
dir pubspec.yaml
```

Descarga las dependencias:

``` powershell
flutter pub get
```

Entre las dependencias principales declaradas en el proyecto se
encuentran:

| Paquete              | Función                                                             |
|----------------------|---------------------------------------------------------------------|
| `cupertino_icons`    | Iconografía de estilo Cupertino.                                    |
| `shared_preferences` | Almacenamiento local de preferencias y datos de la modalidad local. |
| `supabase_flutter`   | Conexión con Supabase y autenticación.                              |
| `flutter_lints`      | Reglas de análisis y buenas prácticas de Dart.                      |

Flutter también instala las dependencias transitivas necesarias.

Si se entrega un archivo `pubspec.lock`, consérvalo y utiliza
`flutter pub get` para respetar las versiones registradas. Si no existe,
el comando lo generará a partir de las restricciones de `pubspec.yaml`.
Para que todos los integrantes trabajen con las mismas versiones,
conviene incluir el `pubspec.lock` de la aplicación en el control de
versiones.

------------------------------------------------------------------------

## 7. Configurar Supabase desde cero

ALOJARIO utiliza Supabase como backend para guardar información del
jugador y sus actividades.

La configuración debe realizarse una vez por entorno de base de datos.
Los demás integrantes pueden utilizar el mismo proyecto Supabase si
tienen autorización y reciben la URL y la clave pública
correspondientes.

### 7.1 Crear un proyecto Supabase

1.  Ingresa a <https://supabase.com/>.

2.  Inicia sesión o crea una cuenta.

3.  Selecciona **New project**.

4.  Asigna un nombre al proyecto, por ejemplo:

    ``` text
    alojario
    ```

5.  Selecciona una región apropiada.

6.  Define una contraseña segura para la base de datos y guárdala fuera
    del código Flutter.

7.  Espera a que Supabase termine de crear el proyecto.

### 7.2 Activar autenticación anónima

El proyecto utiliza autenticación anónima para identificar cada perfil
de prueba sin solicitar correo ni contraseña.

En el panel de Supabase:

1.  Abre **Authentication**.
2.  Busca **Sign In / Providers** o la sección equivalente de
    proveedores de acceso.
3.  Localiza **Anonymous Sign-Ins**.
4.  Activa el inicio de sesión anónimo.
5.  Guarda los cambios.

La ubicación exacta de esta opción puede variar según la versión del
panel de Supabase.

### 7.3 Ejecutar las migraciones SQL

En la raíz del proyecto se encuentra:

``` text
supabase/
└── migrations/
    ├── 202612040001_alojario.sql
    └── 202612040002_accesorios_combinados.sql
```

Para crear una base de datos nueva:

1.  Abre el proyecto en Supabase.

2.  Entra en **SQL Editor**.

3.  Selecciona **New query**.

4.  Abre localmente el archivo:

    ``` text
    supabase/migrations/202612040001_alojario.sql
    ```

5.  Copia todo su contenido.

6.  Pégalo en SQL Editor y ejecútalo.

7.  Crea una segunda consulta.

8.  Copia todo el contenido de:

    ``` text
    supabase/migrations/202612040002_accesorios_combinados.sql
    ```

9.  Ejecuta la segunda migración después de la primera.

La primera migración crea las tablas, políticas RLS y funciones RPC
principales. La segunda amplía el equipamiento para permitir accesorios
de cabeza y mochila por separado.

**Advertencia para bases de datos existentes:** si el proyecto Supabase
ya está conectado y funcionando, no vuelvas a ejecutar la migración
inicial por rutina. Comprueba qué migraciones ya se aplicaron. Ejecuta
únicamente las que falten y sean compatibles con el esquema actual. No
borres tablas ni desactives RLS para solucionar errores.

### 7.4 Tablas principales

| Tabla                  | Información                                                      |
|------------------------|------------------------------------------------------------------|
| `player_profiles`      | Perfil, apodo, mascota, saldo de gotitas y accesorios equipados. |
| `player_activities`    | Actividades completadas y recompensas otorgadas.                 |
| `player_inventory`     | Accesorios comprados por cada jugador.                           |
| `player_game_progress` | Progreso estructurado de los juegos.                             |
| `auth.users`           | Identidad administrada por Supabase Auth.                        |

Las operaciones sensibles, como registrar perfiles, completar
actividades, otorgar recompensas y comprar accesorios, utilizan
funciones RPC definidas en SQL.

Las tablas tienen Row Level Security (RLS). Las políticas restringen la
lectura a los datos del usuario autenticado y las escrituras se realizan
mediante las funciones autorizadas.

------------------------------------------------------------------------

## 8. Configurar la URL y la clave pública de Supabase

El proyecto utiliza variables de compilación (`--dart-define-from-file`)
para recibir la configuración.

En la raíz del proyecto existe este archivo de ejemplo:

``` text
supabase_config.example.json
```

### 8.1 Crear el archivo local

Abre PowerShell en la raíz del proyecto y ejecuta:

``` powershell
Copy-Item supabase_config.example.json supabase_config.json
```

### 8.2 Obtener las credenciales

En Supabase:

1.  Abre **Project Settings**.
2.  Busca **API** o **Connect**, según la interfaz disponible.
3.  Copia:
    - Project URL.
    - Publishable key (clave pública).

### 8.3 Editar `supabase_config.json`

El contenido debe tener esta estructura:

``` json
{
  "SUPABASE_URL": "https://TU-PROYECTO.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_TU_CLAVE_PUBLICA"
}
```

Reemplaza los valores de ejemplo por los de tu propio proyecto.

No cambies los nombres de las propiedades: deben coincidir exactamente
con las variables que lee `app_dependencies.dart`.

**Seguridad:**

- Nunca utilices `service_role`, `sb_secret_...` ni la contraseña de
  PostgreSQL dentro de Flutter.
- No publiques `supabase_config.json` en GitHub.
- El archivo real está excluido mediante `.gitignore`.
- La clave publicable está diseñada para ser utilizada desde clientes,
  pero la seguridad depende de mantener RLS y las funciones SQL
  correctamente configuradas.

------------------------------------------------------------------------

## 9. Ejecutar ALOJARIO

### 9.1 Verificar dispositivos disponibles

``` powershell
flutter devices
```

El comando muestra los dispositivos detectados, como Chrome, emuladores
Android o teléfonos conectados.

### 9.2 Ejecutar en Google Chrome con Supabase

Desde la raíz del proyecto:

``` powershell
flutter run -d chrome --dart-define-from-file=supabase_config.json
```

La aplicación se compilará y abrirá en Chrome.

### 9.3 Ejecutar en Android

1.  Inicia un emulador desde Android Studio o conecta un teléfono.

2.  Activa las opciones de desarrollador y la depuración USB si utilizas
    un dispositivo físico.

3.  Acepta el permiso de depuración cuando aparezca en el teléfono.

4.  Comprueba que Flutter detecte el dispositivo:

    ``` powershell
    flutter devices
    ```

5.  Ejecuta:

    ``` powershell
    flutter run --dart-define-from-file=supabase_config.json
    ```

Si hay varios dispositivos conectados, utiliza el identificador que
aparece en `flutter devices`:

``` powershell
flutter run -d ID_DEL_DISPOSITIVO --dart-define-from-file=supabase_config.json
```

### 9.4 Ejecutar en modo DEMO local

Para revisar la interfaz sin conectarse a Supabase:

``` powershell
flutter run -d chrome --dart-define=ALOJARIO_DEMO=true
```

En Android:

``` powershell
flutter run -d ID_DEL_DISPOSITIVO --dart-define=ALOJARIO_DEMO=true
```

**Importante:** DEMO LOCAL no equivale a una conexión real con Supabase.
Los datos de esta modalidad no se sincronizan con la base de datos
remota.

Para probar persistencia en la nube, utiliza siempre el archivo
`supabase_config.json`.

------------------------------------------------------------------------

## 10. Comprobar que Supabase funciona

Después de ejecutar la aplicación con las credenciales correctas:

1.  Registra un perfil de prueba con un apodo ficticio.
2.  Selecciona una mascota.
3.  Comprueba que la aplicación complete el registro.
4.  Abre el panel de Supabase.
5.  Entra en **Table Editor → player_profiles**.
6.  Verifica que aparezca el perfil.
7.  Completa una actividad.
8.  Comprueba el registro correspondiente en `player_activities`.
9.  Revisa `player_game_progress` cuando el juego guarde progreso
    estructurado.
10. Compra un accesorio con las gotitas obtenidas y verifica
    `player_inventory`.
11. Cierra y vuelve a abrir la aplicación para comprobar que la misma
    sesión recupera los datos.

También puedes consultar las actividades con SQL:

``` sql
select
  p.display_name,
  a.activity_id,
  a.reward_amount,
  a.completed_at
from public.player_activities a
join public.player_profiles p
  on p.user_id = a.user_id
order by a.completed_at desc;
```

Para revisar perfiles:

``` sql
select
  user_id,
  display_name,
  mascot,
  drop_balance,
  stars,
  created_at
from public.player_profiles
order by created_at desc;
```

### Importante sobre el uso en varias computadoras

La aplicación utiliza autenticación anónima. Cada instalación o sesión
anónima nueva puede crear un `user_id` diferente.

Por lo tanto:

- Varias computadoras pueden conectarse al mismo proyecto Supabase.
- Cada una puede registrar y guardar sus propios perfiles.
- El mismo apodo no identifica al mismo jugador.
- Los datos no se comparten automáticamente entre computadoras.
- Si se desinstala la aplicación o se pierde la sesión anónima, puede
  perderse el acceso al perfil remoto asociado.

Para que un mismo niño recupere su perfil desde diferentes dispositivos,
sería necesario implementar un mecanismo adicional de autenticación o
vinculación de cuenta. No debe suponerse que el apodo permite recuperar
el progreso.

Por privacidad, utiliza apodos ficticios durante las pruebas y no
solicites datos personales innecesarios de menores.

------------------------------------------------------------------------

## 11. Arquitectura del proyecto

ALOJARIO está organizado por funcionalidades (`features`) y utiliza
separación de responsabilidades.

Estructura general:

``` text
lib/
├── core/
│   ├── di/
│   ├── theme/
│   └── widgets/
│
├── features/
│   ├── onboarding/
│   ├── inicio/
│   ├── jugador/
│   ├── explorar/
│   ├── minijuegos/
│   ├── trivia/
│   ├── limpieza/
│   ├── rio_hoy/
│   ├── retos/
│   └── premios/
│
└── main.dart

assets/
└── imagenes/
    └── barrios/

supabase/
└── migrations/

test/
```

### Responsabilidad de las capas

| Capa           | Responsabilidad                                                                    |
|----------------|------------------------------------------------------------------------------------|
| `presentation` | Pantallas, widgets, animaciones, interacción y estado visual.                      |
| `domain`       | Entidades, reglas de negocio, contratos y casos de uso.                            |
| `data`         | Modelos, fuentes de datos y repositorios que implementan los contratos.            |
| `core`         | Configuración compartida, tema, inyección de dependencias y widgets reutilizables. |

### Flujo general de datos

``` text
Usuario
   ↓
Presentation (pantalla / widget)
   ↓
Domain (caso de uso y reglas)
   ↓
Repository (contrato)
   ↓
Data (implementación y datasource)
   ↓
Supabase Auth / PostgreSQL / RPC
```

El archivo `lib/core/di/app_dependencies.dart` inicializa las
dependencias y selecciona la implementación de datos según la
configuración de Supabase.

------------------------------------------------------------------------

## 12. Ejecutar análisis y pruebas

Antes de entregar cambios o ejecutar una compilación, utiliza:

``` powershell
flutter analyze
flutter test
```

Para ejecutar una prueba específica:

``` powershell
flutter test test/NOMBRE_DE_LA_PRUEBA.dart
```

Para limpiar archivos generados y volver a descargar dependencias:

``` powershell
flutter clean
flutter pub get
```

`flutter clean` elimina artefactos de compilación; no borra las tablas
de Supabase ni reemplaza las credenciales.

------------------------------------------------------------------------

## 13. Generar compilaciones

### APK para pruebas Android

Con Supabase configurado:

``` powershell
flutter build apk --release --dart-define-from-file=supabase_config.json
```

El APK se genera normalmente en:

``` text
build/app/outputs/flutter-apk/app-release.apk
```

Para instalarlo en un dispositivo conectado:

``` powershell
flutter install
```

> La configuración de firma del proyecto debe revisarse antes de
> distribuir una versión de producción. Una compilación de prueba no
> equivale a una versión firmada y preparada para Google Play.

### Aplicación web

``` powershell
flutter build web --release --dart-define-from-file=supabase_config.json
```

Los archivos generados se encuentran en:

``` text
build/web/
```

Esta carpeta puede desplegarse en un servicio de hosting web compatible
con Flutter Web. Debe configurarse el hosting para servir `index.html`
como punto de entrada de las rutas de la aplicación.

------------------------------------------------------------------------

## 14. Errores frecuentes y soluciones

### Error: `flutter no se reconoce como un comando`

**Causa:** Flutter no está agregado al `Path`.

**Solución:**

1.  Comprueba dónde descomprimiste Flutter.

2.  Agrega `C:\src\flutter\bin` al `Path`.

3.  Reinicia PowerShell y VS Code.

4.  Ejecuta:

    ``` powershell
    flutter doctor
    ```

### Error: `No está activa la conexión a Supabase`

**Causas posibles:**

- No existe `supabase_config.json`.
- La URL está mal escrita.
- La clave pública es incorrecta.
- Se ejecutó sin `--dart-define-from-file`.
- No está habilitado el inicio de sesión anónimo.
- Hay un problema de red.

**Solución:**

1.  Comprueba que `supabase_config.json` esté en la raíz, junto a
    `pubspec.yaml`.

2.  Verifica los nombres `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY`.

3.  Comprueba las credenciales en Supabase.

4.  Verifica el proveedor de autenticación anónima.

5.  Ejecuta nuevamente con:

    ``` powershell
    flutter run -d chrome --dart-define-from-file=supabase_config.json
    ```

### Error: `permission denied` o error de RLS

**Causa:** faltan políticas o permisos en la base de datos, o la sesión
no está autenticada.

**Solución:**

- Comprueba que las migraciones necesarias se hayan aplicado.
- Verifica que Anonymous Sign-Ins esté habilitado.
- Revisa que la sesión exista.
- Consulta los errores de Supabase.
- No desactives RLS ni concedas acceso público indiscriminado a las
  tablas.

### Error: no aparece el perfil en `player_profiles`

**Solución:**

1.  Comprueba que el registro haya terminado sin errores.
2.  Revisa la terminal de Flutter.
3.  Verifica que la aplicación esté conectada al proyecto Supabase
    correcto.
4.  Revisa Authentication → Users para confirmar que existe una sesión
    anónima.
5.  Comprueba que se ejecutó la función de registro y que las
    migraciones están aplicadas.

### Error de Gradle o Java

**Solución:**

1.  Abre Android Studio.

2.  Revisa el JDK configurado para Gradle.

3.  Utiliza un JDK compatible con la configuración Gradle del proyecto.

4.  Ejecuta:

    ``` powershell
    flutter doctor -v
    flutter clean
    flutter pub get
    ```

### Error de dependencias

Ejecuta:

``` powershell
flutter clean
flutter pub get
flutter analyze
```

Si continúa, revisa el mensaje completo de la terminal antes de cambiar
versiones en `pubspec.yaml`.

### No aparece el dispositivo Android

Ejecuta:

``` powershell
flutter devices
```

Comprueba que el emulador esté iniciado o que el teléfono tenga
depuración USB habilitada.

------------------------------------------------------------------------

## 15. Buenas prácticas para trabajar en equipo

1.  Trabajar siempre desde la raíz que contiene `pubspec.yaml`.
2.  No subir `supabase_config.json` a GitHub.
3.  No compartir claves secretas ni contraseñas de PostgreSQL.
4.  Mantener actualizados `pubspec.yaml` y `pubspec.lock`.
5.  No borrar migraciones SQL que ya fueron aplicadas en una base
    compartida.
6.  Crear nuevas migraciones incrementales para cambios de estructura.
7.  Ejecutar `flutter analyze` y `flutter test` antes de subir cambios.
8.  No modificar el esquema remoto sin coordinarlo con el equipo.
9.  Utilizar apodos ficticios para las pruebas con menores.
10. Documentar nuevas variables de entorno, dependencias y migraciones.

### Flujo recomendado al recibir cambios

``` powershell
git pull
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --dart-define-from-file=supabase_config.json
```

Si se trabaja con ramas, cambiar a la rama correspondiente antes de
descargar o integrar cambios.

------------------------------------------------------------------------

## 16. Enlaces oficiales

- Flutter: <https://flutter.dev/>
- Instalar Flutter en Windows:
  <https://docs.flutter.dev/get-started/install/windows>
- Documentación de Flutter: <https://docs.flutter.dev/>
- Dart: <https://dart.dev/>
- Visual Studio Code: <https://code.visualstudio.com/>
- Android Studio: <https://developer.android.com/studio>
- Supabase: <https://supabase.com/>
- Supabase Flutter:
  <https://supabase.com/docs/reference/dart/introduction>
- Supabase Auth: <https://supabase.com/docs/guides/auth>

------------------------------------------------------------------------

## 17. Lista de verificación para una instalación nueva

Antes de considerar que ALOJARIO está correctamente instalado en otra
computadora, comprueba:

- [ ] Flutter instalado y reconocido por PowerShell.
- [ ] Dart 3.8 o superior disponible.
- [ ] `flutter doctor` revisado.
- [ ] Android Studio y Android SDK configurados, si se utilizará
  Android.
- [ ] VS Code con extensiones Flutter y Dart.
- [ ] Proyecto abierto desde la carpeta que contiene `pubspec.yaml`.
- [ ] Dependencias descargadas con `flutter pub get`.
- [ ] Proyecto Supabase creado o acceso al proyecto compartido.
- [ ] Autenticación anónima habilitada.
- [ ] Migraciones SQL aplicadas en el orden correcto.
- [ ] `supabase_config.json` creado con URL y clave publicable válidas.
- [ ] Aplicación ejecutada con el comando correspondiente.
- [ ] Perfil de prueba visible en `player_profiles`.
- [ ] Actividades y progreso comprobados en Supabase.
- [ ] `flutter analyze` ejecutado.
- [ ] `flutter test` ejecutado.

**Con estos pasos, otra persona puede preparar su entorno, instalar las
dependencias, configurar su conexión autorizada a Supabase y ejecutar
ALOJARIO sin depender de la computadora donde se desarrolló
originalmente.**
=======
# ALOJARIO — avance de animaciones y Supabase (diciembre 2026)

**IMPORTANTE:** Esta versión parte del proyecto infantil anterior y añade una sopa de letras animada, sincronización opcional con Supabase y las pruebas asociadas. Para conectar la nube, **lee primero `SUPABASE_GUIA_DE_INSTALACION.md`** y ejecuta el SQL de `supabase/migrations/202612040001_alojario.sql`. Sin variables de entorno funciona únicamente como **DEMO LOCAL**.

Documentación técnica del avance: `README_AVANCE_ANIMACIONES.md`.

---

# ALOJARIO — 34 vistas/estados de Figma

Esta versión conserva las funcionalidades de ALOJARIO, añade minijuegos, tienda con
compras de gotitas, liga local, 4 niveles de trivia y progreso persistente.

**Ver `PANTALLAS_FIGMA_34.md` para el inventario y limitaciones reales.**

Los documentos `ARQUITECTURA_Y_CAMBIOS.md` y `CAMBIOS_NAVEGACION_Y_GOTITAS.md`
corresponden a entregas anteriores y se conservan únicamente como historial.


Para ejecutar: `flutter pub get`, `flutter analyze`, `flutter test`, `flutter run`.

---

# ALOJARIO — Guardianes del agua de Loja

Proyecto Flutter reorganizado por **Clean Architecture por características (features)**, de acuerdo con la diapositiva proporcionada.

## Ejecución

1. Abre esta carpeta (la que contiene `pubspec.yaml`) en VS Code o Android Studio.
2. Instala Flutter y configura un emulador o dispositivo.
3. Ejecuta `flutter doctor`, `flutter pub get`, `flutter analyze`, `flutter test` y `flutter run`.
4. Para cambiar recursos de splash o ícono, consulta `ARQUITECTURA_Y_CAMBIOS.md`.

**No se necesita Firebase para utilizar esta versión.** Conserva los juegos, las zonas y las ilustraciones originales del proyecto `alojario.zip`.

> Se incorporó un splash nativo para Android e iOS y una pantalla Flutter animada. El progreso sigue almacenado **en memoria**: se pierde al reiniciar la aplicación. Las referencias exactas del Figma todavía requieren acceso a los elementos del diseño para cotejar estilos y medidas.
>>>>>>> 6a041aa3ccc45750e8d1d8e3a4bacade9f8176c2
