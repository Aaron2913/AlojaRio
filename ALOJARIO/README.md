# AlojaRio · Guardianes del Agua de Loja

Juego educativo en Flutter. El jugador explora 13 barrios de Loja, resuelve retos y gana gotitas para equipar a su compañero. La trivia clásica y los juegos por niveles tienen reglas de progreso diferentes.

## Ejecutar desde esta carpeta

En el repositorio Git, abre `ALOJARIO/`, donde están `pubspec.yaml` y `lib/main.dart`. El entorno comprobado para las pruebas locales usa Flutter 3.47.7 y Dart 3.13.5.

```powershell
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
```

Elige un modo de arranque. Sin configuración, la aplicación muestra un error.

### Demostración local de desarrollo

```powershell
flutter run -d chrome --dart-define=ALOJARIO_DEMO=true
```

El perfil y las partidas se guardan en las preferencias locales. Borrar esos datos elimina el progreso local. No se transfiere automáticamente a Supabase. La demostración está deshabilitada en compilaciones de distribución.

### Supabase de pruebas

Sigue la [guía de instalación](SUPABASE_GUIA_DE_INSTALACION.md). En una base de pruebas nueva aplica las [trece migraciones en orden](supabase/FASE_3.md) y habilita el inicio de sesión anónimo. Con las nueve primeras aplicadas, ejecuta la [revisión previa](supabase/revisar_antes_de_10.sql) antes de la [migración de integridad](supabase/migrations/202612190003_integridad_juego.sql). A continuación aplica la [migración de operaciones del jugador](supabase/migrations/202612190004_operaciones_jugador.sql). Después aplica la [migración de sesiones](supabase/migrations/202612190005_sesiones.sql). Prepara el [bucket de fotos](docs/auditoria/07-configuracion-y-ejecucion.md) y aplica la [migración 13](supabase/migrations/202612190006_fotos_barrios.sql). Confirma el resultado con la [verificación del esquema](supabase/verificar_esquema.sql). Copia `supabase_config.example.json` a `supabase_config.json` junto al manifiesto de Flutter y completa la URL y la clave publicable. Preserva cualquier configuración existente.

```powershell
flutter run --dart-define-from-file=supabase_config.json
```

Si falta la sesión, elige **Jugar como invitado** para comenzar. El juego avisa antes de cerrar la sesión desde **Mi perfil** porque un invitado sin credencial vinculada pierde el acceso al salir. Consulta la [guía de autenticación y pruebas](docs/auditoria/05-seguridad-y-politicas-rls.md).

La sesión anónima identifica al jugador. Perderla puede impedir recuperar su perfil aunque los datos persistan en PostgreSQL. Usa únicamente una [clave de cliente de Supabase](https://supabase.com/docs/guides/getting-started/api-keys). Revisa el archivo **antes de compilar** porque los valores de compilación pueden quedar en el binario.

## Estado del proyecto

La [arquitectura actualizada](docs/auditoria/02-arquitectura-actualizada.md) describe la navegación, los controladores de juego, el catálogo y las pruebas de separación de capas.

En **Mapa → Buscar barrios y juegos** puedes filtrar por zona, río, juego y avance de la historia. En **Premios → Tienda de gotitas** puedes ordenar por precio o consultar qué accesorios puedes comprar con tu saldo.

En modo Supabase, pulsa **Actualizar datos** o desliza hacia abajo en Inicio, Mapa, Juegos o Premios para consultar tu saldo, progreso y catálogo. Al regresar del segundo plano, el juego espera a que cierres cualquier partida o formulario abierto antes de actualizar estas pestañas. Si falla la conexión, conservas la última consulta válida y puedes pulsar **Reintentar**.

El [informe de las fases 9 a 13](docs/auditoria/06-pruebas-y-resultados.md) recoge la cobertura de pruebas y las verificaciones pendientes. La [consulta administrativa de solo lectura](supabase/resumen_administrativo.sql) está pensada para el editor SQL de un entorno autorizado.

Consulta la [auditoría inicial](docs/auditoria/01-auditoria-inconsistencias.md) y los [cambios de la fase 2](docs/auditoria/04-datos-quemados-corregidos.md). Las [pruebas de PostgreSQL](supabase/FASE_3.md) crean una instancia temporal aislada. La verificación de extremo a extremo requiere un proyecto Supabase de pruebas.
