# Auditoría inicial de AlojaRio

**Fases 0 y 1 · 19 de diciembre de 2026**

El proyecto revisado es el juego educativo Guardianes del Agua de Loja. El alcance acordado incluye identidad anónima, perfil, barrios, misiones, partidas, recompensas, tienda y liga. No aplica el modelo de alojamientos, reservas, pagos, propietarios ni administración hotelera. No hay un flujo de subida de fotografías por usuarios.

## Punto de partida

- Git se encuentra en la carpeta superior. La rama local `main` estaba limpia en `d6944c3`, igual que la referencia local `origin/main`. Se conservaron las tres ramas de respaldo.
- [GitHub tenía un commit adicional](https://github.com/Aaron2913/AlojaRio/compare/d6944c3c9cd8a9c4d9b2f04937c7ba3ef450bc2d...3a27c962c77113de6887039e0b5f0184f1c7c159) que retiraba exclusivamente `supabase_config.json` de la raíz Git. El código Flutter coincidía. Se mantuvo el archivo local, que contiene una URL HTTPS y una clave de formato publicable. No se usó para conectar, compilar ni probar. No se integró el cambio remoto.
- Un solo `.git` y un único proyecto Flutter bajo `ALOJARIO/`. En esa carpeta están `pubspec.yaml`, `pubspec.lock`, `lib/main.dart` y las seis plataformas. En la raíz Git hay restos generados de una distribución anterior. Carecen de otro manifiesto Flutter.
- Inventario inicial dentro del proyecto de 329 archivos versionados, incluidos 91 Dart en `lib/`, 21 archivos de pruebas Dart, 27 recursos y siete migraciones. Los 124 archivos nativos y web se distribuyen entre Android (21), iOS (40), Linux (10), macOS (28), web (7) y Windows (18). Se revisaron manifiestos, permisos, configuración, dependencias, documentación, referencias, grafo de imports, flujos del juego, repositorios, SQL y pruebas. No hay carpeta `integration_test/`.
- No se detectaron imports locales rotos, referencias literales a imágenes ausentes, recursos idénticos por hash, marcadores `UnimplementedError` ni claves privadas de los formatos buscados en los textos versionados. Esto no certifica todo el historial. Los recursos pesan 1 243 310 bytes en conjunto.

## Diagnóstico

20 hallazgos iniciales. Ninguno crítico confirmado, 5 altos, 12 medios y 3 bajos. Cuatro correcciones locales y 16 pendientes. Las rutas se indican desde la carpeta Flutter salvo que empiecen por `../`. Las abreviaturas de archivos Dart se refieren a sus nombres únicos en `lib/`.

| ID | Gravedad | Archivo y causa | Impacto | Acción y estado |
|---|---|---|---|---|
| 01 | Alto | `supabase_jugador_repository.dart` sustituía campos ausentes por cero, cadenas vacías o Goti. Convertía identificadores nulos en texto. | Una respuesta incompleta podía reemplazar un perfil válido. | **Corregido** en `perfil_supabase.dart`. Se validan las tres lecturas antes de sustituir la caché. Se piden solo las columnas utilizadas. |
| 02 | Alto | `core/di/app_dependencies.dart` excluía únicamente claves con un prefijo secreto literal. | Una credencial errónea podía llegar al SDK. | **Corregido el filtro de arranque**. Admite formato publicable y JWT heredado con rol anon. Rechaza credenciales en la URL. Se debe revisar el archivo antes de compilar porque el filtro actúa cuando ya existe el binario. [Claves de Supabase](https://supabase.com/docs/guides/getting-started/api-keys). |
| 03 | Alto | `macos/Runner/{DebugProfile,Release}.entitlements` activaban el sandbox sin salida de red. | Riesgo de bloqueo de las consultas en macOS. | **Corregido** según [Flutter](https://docs.flutter.dev/data-and-backend/networking). XML verificado en ambos archivos. Falta ejecutar en un Mac. |
| 04 | Alto | `liga_cristalino.dart` usa tres nombres y 120, 100 y 80 puntos incluso en modo nube. `tab_premios.dart` enlaza ese podio. | El puesto mostrado es ficticio aunque el texto advierta que es ilustrativo. | Pendiente. Fase 2. Calcular la posición y el podio con información real y mínima, sin exponer apodos ni identificadores de otros niños. Incluir empate, vacío, error y reintento. |
| 05 | Alto | `202612180001_consolidar_progreso_recompensas.sql` valida identidad, secuencia y rangos, pero la mayoría de juegos solo comunica el resultado. Incluye cinco niveles históricos de `trivia_clasica` distintos de `trivia_agua`. | El saldo y la futura clasificación no acreditan por sí mismos que se haya resuelto cada reto. | Pendiente. Definir qué actividades siguen vigentes y validar en servidor la evidencia de finalización antes de contabilizar resultados competitivos. Conservar el historial. |
| 06 | Medio | `accesorio.dart`, `progression_niveles.dart`, `reto_sector.dart` y migraciones 2 y 7 repiten precios e importes. | La interfaz puede anunciar un valor distinto al cobrado tras un cambio SQL. | Pendiente. Fase 2. Consultar el catálogo remoto, mantener el cálculo transaccional y comprobar paridad. |
| 07 | Medio | `rio_hoy.dart` muestra un desafío fijo como diario y un bloque de clima sin fuente. `cabecera_aventura.dart` menciona un saldo de diseño. | Se mezcla información educativa con datos que parecen actuales. | Pendiente. Fase 2. Distinguir material educativo de contenido dinámico, eliminar referencias de diseño y presentar solo observaciones vigentes o un estado vacío. |
| 08 | Medio | `barrio_repository_local.dart`, `misiones_sauces_local_datasource.dart`, `preguntas_local_datasource.dart`, `niveles_local_datasource.dart`, `sopa_letras_local_datasource.dart` y páginas de juegos contienen los contenidos. | Cambiarlos requiere recompilar y una revisión de tablero puede invalidar una partida. | Pendiente. Versionar contenido editable y referenciar la versión guardada. Distinguir ilustraciones y reglas del motor de datos publicados. |
| 09 | Medio | `supabase_jugador_datasource.dart` inicia una sesión anónima. Tras perder el almacenamiento local en un arranque nuevo no hay identidad recuperable. | Se puede perder el acceso al progreso aunque las filas sigan en la base. | Pendiente. Explicar el límite y diseñar una recuperación apropiada para el público antes de prometer acceso entre dispositivos. |
| 10 | Medio | `supabase_jugador_repository.dart` consulta perfil, actividades e inventario por separado después de cada escritura de perfil. | Tres consultas adicionales pueden reflejar momentos diferentes si hay operaciones concurrentes. | Pendiente. Evaluar una lectura coherente en una RPC autorizada y medir latencia. Conservar el aviso si una escritura confirmada no se puede releer. |
| 11 | Medio | `aventura_pages.dart`, final de Viaje al pasado, inicia `completarReto` sin esperar y permite repetir la pulsación. | El mensaje de fin puede preceder al fallo de guardado. | Pendiente. Esperar la confirmación, impedir dobles envíos y ofrecer reintento. |
| 12 | Medio | La barra inferior creaba otro Inicio desde pantallas secundarias. El resultado de trivia pendiente se guardaba en la pantalla anterior. | Al cambiar de destino podía perderse el reintento. | Corregido en la [fase 8](02-arquitectura-actualizada.md). La prueba simula el fallo de confirmación, vuelve desde la sopa de letras a Premios y reintenta con el puntaje original. La revisión general de navegación sigue en la fase 9. |
| 13 | Medio | `reglas_desbloqueo_nivel.dart` comprueba solo el nivel anterior en la tarjeta de sopa. `jugador_controller.dart` y SQL exigen secuencia para avanzar. | Con historiales incompletos la tarjeta puede ofrecer un nivel que la partida bloquea. | Pendiente. Compartir la regla del controlador y probar huecos y partidas históricas. |
| 14 | Medio | `partida.dart` marca la partida como recuperada aunque la función de restauración retorne sin aceptar los datos, como en `trivia_niveles.dart`. | Se puede mostrar una recuperación inexistente y sobrescribir después el estado anterior. | Pendiente. Validar toda la partida antes de modificar la vista y recuperar explícitamente versiones desconocidas. |
| 15 | Medio | `android/app/build.gradle.kts` firma release con la configuración debug. Android, Apple, Linux y Windows conservan valores de ejemplo. | No hay identidad de distribución final ni firma de publicación configurada. | Pendiente. Establecer identificadores definitivos con el titular y configurar firma externa al repositorio. |
| 16 | Medio | `test/` usa sustitutos del SDK y `supabase/tests/fixtures/local.sql` simula Auth. No existe prueba integrada de Flutter con PostgREST. | Pueden pasar las pruebas locales y fallar el inicio o la persistencia remotos. | Pendiente. Usar un proyecto aislado con dos identidades, reinicio y fallos de red. |
| 17 | Medio | `README.md`, `README_AVANCE_ANIMACIONES.md` y `SUPABASE_GUIA_DE_INSTALACION.md` contenían arranques contradictorios, referencias inexistentes y una plantilla ausente. | La instalación podía quedar sin configuración o con SQL incompleto. | **Corregido** dentro del proyecto Flutter. Se añadió `supabase_config.example.json` vacío y se verificó la exclusión de la copia local. |
| 18 | Bajo | `../README.md` enumera solo dos migraciones. `../android/`, `../ios/`, `../macos/` y `../.flutter-plugins-dependencies` contienen archivos generados versionados. | Confusión de raíz y rutas específicas de otra instalación. | Pendiente. Unificar la guía superior e inventariar artefactos antes de retirarlos del índice en un cambio separado. Preservar la configuración local antes de sincronizar Git. |
| 19 | Bajo | Archivos fuera del recorrido de `main.dart` y ciclos entre Inicio, juegos, barra y páginas de exploración. | Mantenimiento duplicado y dependencias difíciles de aislar. | En la [fase 8](02-arquitectura-actualizada.md) se eliminaron los ciclos y se reutilizaron el marcador del mapa y la regla de desbloqueo. Se conservaron seis archivos anteriores fuera del recorrido activo. |
| 20 | Bajo | `pubspec.yaml` declara Dart desde 3.8 y el conjunto bloqueado en `pubspec.lock` exige Dart 3.13 y Flutter 3.47. `web/index.html` y `web/manifest.json` conservan la descripción de plantilla. | Un entorno antiguo no reproduce el bloqueo y la instalación web muestra metadatos genéricos. | Pendiente. Comprobar el mínimo soportado, reflejarlo en el manifiesto y ajustar los metadatos antes de publicar. |

### Evidencia de arquitectura

El arranque pasa por `SplashPage`, `AppDependencies` y `JugadorController`. El contrato `JugadorRepository` separa la persistencia local explícita y Supabase. El cliente remoto consulta cuatro tablas y utiliza seis funciones públicas. El modo local usa `SharedPreferences`. Las migraciones aplican RLS de lectura propia y escrituras mediante RPC. Las pruebas locales verificaron esos permisos con identidades simuladas.

El grafo inicial de imports desde `main.dart` deja fuera `explorar_dependencies.dart`, `historia_zona_repository_local.dart`, `historia_zona_repository.dart`, `historia_zona.dart`, `obtener_historia_zona.dart`, `marcador_zona_animado.dart` y `premios.dart`. La pantalla actual `HistoriaZonaPage` abre barrios y la pestaña activa es `TabPremios`. Las pruebas de historias antiguas justifican revisar la compatibilidad antes de limpiar. Ejemplos de ciclos son `Inicio → GuardianesSaucesNorte → partida → figma_page → barra_navegacion → Inicio` y `barrios_zona_page → historia_barrio_page → aventura_pages → historia_zona_page → barrios_zona_page`.

## Comprobaciones reproducibles

Desde la carpeta que contiene `pubspec.yaml`, con PowerShell y el SDK instalado.

```powershell
flutter --version
flutter pub get --offline --enforce-lockfile
flutter analyze --no-pub
flutter test --no-pub --reporter expanded
.\supabase\tests\probar-local.ps1 -PgBin 'C:\Program Files\PostgreSQL\16\bin'
git diff --check
```

| Comprobación | Resultado observado |
|---|---|
| Dependencias | Flutter 3.47.7 y Dart 3.13.5. Resolución desde caché sin cambiar el bloqueo. La caché señaló versiones posteriores de functions_client, http, http_parser, postgrest, supabase, supabase_flutter y yet_another_json_isolate. No se actualizaron ni se consultó el registro en línea. |
| Dart y Flutter | Sin incidencias del analizador antes y después. Pasaron 73 pruebas iniciales y 74 finales. Formato comprobado en los nueve Dart tocados. |
| Regresión | `sincronizacion_test.dart` comprueba respuestas parciales, tipos, inventario, recompensa cero, reintento y filtro de configuración. `niveles_recompensas_test.dart` usa un perfil de prueba completo. |
| PostgreSQL 16.16 | Instancia temporal local detenida al finalizar. Pasaron las siete migraciones, conservación de historial, permisos, 45 niveles SQL, validación de JSON, aislamiento entre dos jugadores, reversiones y tres carreras de compra o recompensa. No se modificaron las migraciones. |
| Límites | Sin conexión a Supabase alojado ni datos reales. No se compiló ni se ejecutó en dispositivos durante esta fase. Quedan pendientes los recorridos reales de interfaz, compilaciones, rendimiento y validación de la configuración de distribución. |

## Siguiente fase

Priorizar los hallazgos 04, 06, 07 y 08. La clasificación debe funcionar con datos agregados que respeten la privacidad de cada jugador. Los cambios de catálogo deben conservar las compras y recompensas históricas. Se necesitan pruebas de listas vacías, pérdida de red, recuperación y ausencia de datos ilustrativos en el modo conectado.
