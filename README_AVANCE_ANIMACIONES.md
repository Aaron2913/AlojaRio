# ALOJARIO — Avance: animaciones y persistencia remota

Proyecto derivado del ZIP **ALOJARIO_Avance_Final_Figma_Infantil(1).zip** (sin reemplazar la arquitectura ni las pantallas existentes).

## Cambios visibles

- **Sopa de letras** con cinco niveles y 23 palabras en total. Cada palabra confirmada conserva su color. El progreso se recupera por nivel.
- **Tienda:** transición de escala al equipar, indicador de operación de compra, espera por validación de Supabase antes de mostrar éxito.
- **Inicio:** barra de progreso con animación suave y contador animado.
- **Registro:** espera a que el perfil se guarde en Supabase antes de navegar al inicio.
- **Conexión** mediante Supabase o modo `DEMO` explícito.

## Archivos que debes exponer

1. `lib/features/minijuegos/presentation/pages/sopa_letras.dart`: selección, animaciones, `StatefulWidget` y `setState()`.
2. `lib/features/minijuegos/domain/usecases/validar_trayecto_letras.dart`: regla para elegir letras vecinas alineadas.
3. `lib/features/minijuegos/data/datasources/sopa_letras_local_datasource.dart` construye la cuadrícula con los datos del catálogo.
4. `lib/features/jugador/domain/repositories/jugador_repository.dart` define el contrato de acciones del jugador.
5. `lib/features/jugador/presentation/state/jugador_controller.dart`: coordina las acciones y notifica cambios a la UI.
6. `lib/features/jugador/data/repositories/supabase_jugador_repository.dart`: obtiene y convierte el estado remoto.
7. `lib/features/jugador/data/datasources/supabase_jugador_datasource.dart`: consultas/RPC contra Supabase.
8. Las [trece migraciones](supabase/FASE_3.md) definen tablas, permisos y validaciones SQL.
9. `lib/core/di/app_dependencies.dart`: determina cómo conectar repositorio local o remoto en el arranque.

## Para ejecutar

Consulta primero **SUPABASE_GUIA_DE_INSTALACION.md**. En resumen:

```powershell
flutter pub get
flutter analyze
flutter test
# demo visual sin base de datos:
flutter run --dart-define=ALOJARIO_DEMO=true
# conexión real después de crear tu proyecto Supabase y su SQL:
flutter run --dart-define-from-file=supabase_config.json
```

La versión **NO** utiliza contraseña ni `service_role` de Supabase en el teléfono. Los datos del jugador se guardan en PostgreSQL cuando el modo Supabase está configurado. En demo, el modo local se marca en pantalla.
