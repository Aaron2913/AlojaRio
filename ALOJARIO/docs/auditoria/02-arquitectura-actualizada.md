# Fase 8 · Arquitectura de Guardianes del Agua de Loja

La aplicación mantiene la organización por funcionalidades y el estado con `ChangeNotifier`. Se conservaron las firmas de las operaciones de Supabase, la estructura de las partidas y la separación entre el cliente conectado y la demostración.

## Recorrido de una acción

Cuando el jugador acierta una palabra, la pantalla recoge el gesto. El tablero comprueba las casillas y la palabra. El controlador solicita el guardado a través de `JugadorController`, que ordena las operaciones del jugador. El repositorio elegido al iniciar la aplicación confirma el resultado con la fuente de datos. Si falla la red, se conserva el avance en pantalla y se ofrece reintentar. Al terminar, la confirmación del premio espera al guardado de la solución.

| Responsabilidad | Archivos principales |
| --- | --- |
| Configuración y arranque | [ConfiguracionJuego](../../lib/core/config/configuracion_juego.dart) valida el modo, la URL y la clave de cliente. [AppDependencies](../../lib/core/di/app_dependencies.dart) inicializa el SDK y construye las dependencias. |
| Sesión y errores | [SesionJuego](../../lib/core/network/sesion_juego.dart) gestiona la identidad. [ErroresSupabase](../../lib/core/network/errores_supabase.dart) reconoce errores de sesión en Auth, PostgREST y Storage. [NetworkConfig](../../lib/core/network/network_config.dart) aplica el tiempo de espera. |
| Dominio del catálogo | [Catalogo](../../lib/features/catalogo/domain/catalogo.dart) valida el contenido, las actividades y los pasos del mapa. Conserva los tipos gráficos de Flutter usados por las ilustraciones y el crucigrama. |
| Lectura y conversión | [CatalogoJuego](../../lib/features/catalogo/data/catalogo_juego.dart) transforma los datos publicados y la edición de demostración. El [formato de fecha](../../lib/core/formatos/fecha.dart) conserva el día recibido de Loja. El juego usa gotitas enteras y carece de importes monetarios. |
| Perfil y persistencia | [JugadorController](../../lib/features/jugador/presentation/state/jugador_controller.dart) consume el [contrato de repositorio](../../lib/features/jugador/domain/repositories/jugador_repository.dart). El [repositorio remoto](../../lib/features/jugador/data/repositories/supabase_jugador_repository.dart) coordina las lecturas y escrituras del [origen Supabase](../../lib/features/jugador/data/datasources/supabase_jugador_datasource.dart). |
| Navegación | [Navegación compartida](../../lib/core/navigation/navegacion.dart) construye las rutas y transiciones. La barra vuelve al Inicio de la sesión y selecciona la pestaña solicitada. Los diálogos y las pantallas siguen devolviendo sus propios resultados. |

## Hallazgos y correcciones

- **Inicio y mapa.** El cambio de pestaña creaba otra raíz y podía perder una trivia pendiente. Ahora se reutiliza la ruta registrada por Inicio. La pantalla del [sector La Tebaida](../../lib/features/explorar/presentation/pages/sector_tebaida.dart) quedó separada de las páginas que abren el mapa. Se rompieron los ciclos de importación entre Inicio, la barra y las rutas de exploración.
- **Sopa de letras.** La pantalla original de 844 líneas mezclaba navegación, selección, temporizadores, almacenamiento y presentación. El [tablero](../../lib/features/minijuegos/domain/entities/tablero_sopa.dart) valida el recorrido y restaura el avance. El [controlador](../../lib/features/minijuegos/presentation/state/sopa_controller.dart) gestiona carga, reintentos y confirmación. El selector, el tablero visual y la victoria tienen vistas independientes. Una selección nueva cancela el aviso de error anterior.
- **Trivia.** Ambas modalidades usan [Pregunta](../../lib/features/trivia/domain/entities/pregunta.dart) y [TriviaController](../../lib/features/trivia/presentation/state/trivia_controller.dart). Las [reglas de puntuación](../../lib/features/trivia/domain/reglas_trivia.dart) se aplican al catálogo, el perfil y la finalización. Restaurar la última respuesta de una lección permite reintentar sin sumar otro punto.
- **Desbloqueo.** El menú y los juegos consultan la [misma regla](../../lib/features/minijuegos/domain/usecases/reglas_desbloqueo_nivel.dart). Un nivel histórico puede repetirse. Avanzar a uno nuevo exige haber completado la secuencia anterior.
- **Sauces Norte.** Se separó el selector de estaciones de la pantalla de nivel. [AvanceSauces](../../lib/features/sauces_norte/domain/entities/avance_sauces.dart) valida los hallazgos y conserva el índice de la misión.
- **Limpieza.** El controlador recibe los residuos del catálogo por parámetro. Las pruebas que necesitan la edición de demostración la proporcionan explícitamente.

## Compatibilidad y alcance

Se revisaron 114 archivos Dart de `lib`. Desde `main.dart` se alcanzan 108 por importación o exportación. Se conservaron fuera del recorrido activo los cinco archivos de la antigua historia por zona y la antigua pantalla `Premios`. La [prueba histórica de zonas](../../test/historia_zonas_test.dart) usa ese repositorio local. El juego actual utiliza los barrios del catálogo y `TabPremios`. El [marcador animado](../../lib/features/explorar/presentation/widgets/marcador_zona_animado.dart) vuelve a usarse en el mapa con el nombre de cada zona.

La raíz conserva el reintento de trivia al cambiar de pantalla dentro de la misma sesión. Esa prueba no cubre el cierre del proceso con una confirmación pendiente. Los resultados persistidos siguen dependiendo de la confirmación del repositorio.

## Verificación

La suite completó 117 pruebas con `CONTRATO_POSTGRES=true` y las respuestas sintéticas de PostgreSQL local. Flutter terminó el análisis sin incidencias. La compilación web de distribución con configuración de prueba pasó el [verificador del cliente](../../tool/verificar-catalogo-web.ps1), que busca las diez RPC seleccionadas y el bucket sin los textos de demostración comprobados. No se accedió a Supabase remoto.

La [prueba de arquitectura](../../test/arquitectura_test.dart) recorre las directivas de Dart para detectar ciclos y dependencias directas indebidas entre dominio, presentación y datos. Las pruebas de [minijuegos](../../test/estado_minijuegos_test.dart) y [navegación](../../test/navegacion_test.dart) cubren la restauración, las selecciones y el reintento de una trivia tras volver desde otra pantalla.

Desde la carpeta que contiene `pubspec.yaml` se puede ejecutar la comprobación local.

```powershell
flutter analyze --no-pub
flutter test --no-pub test/arquitectura_test.dart test/estado_minijuegos_test.dart test/navegacion_test.dart test/reglas_desbloqueo_nivel_test.dart
```

Para incluir el contrato con PostgreSQL local, genera las respuestas sintéticas y ejecuta la suite completa siguiendo la [guía de pruebas](../../supabase/FASE_3.md). El [informe de la fase 9](06-pruebas-y-resultados.md) detalla las correcciones de navegación y la cobertura de los recorridos.
