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
