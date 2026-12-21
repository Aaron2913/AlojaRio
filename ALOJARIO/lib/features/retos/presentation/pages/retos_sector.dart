import 'package:alojario/core/navigation/navegacion.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import 'package:alojario/features/jugador/domain/entities/resultado_actividad.dart';

mixin _GuardadoReto<T extends StatefulWidget> on State<T> {
  ResultadoActividad? resultado;
  bool guardando = false;
  bool error = false;

  Future<void> guardar(RetoSector reto) async {
    if (guardando || resultado != null) return;
    setState(() {
      guardando = true;
      error = false;
    });
    try {
      resultado = await AppDependencies.jugadorController.completarSector(reto);
    } catch (_) {
      error = true;
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  Widget continuar(RetoSector reto, String texto, Widget destino) => Column(
    children: [
      if (error)
        const Text('No pudimos confirmar tu avance. Inténtalo de nuevo.')
      else if (resultado != null)
        Text(
          resultado!.premio == 0 ? '¡Reto guardado!' : resultado!.mensajePremio,
        ),
      const SizedBox(height: 8),
      BotonAlojario(
        texto: error
            ? 'REINTENTAR'
            : resultado == null
            ? 'GUARDANDO…'
            : texto,
        onPressed: error
            ? () => guardar(reto)
            : resultado == null
            ? null
            : () => reemplazarPagina(context, destino),
      ),
    ],
  );
}

// Solo se marcan los elementos confirmados. Si la app se cerró entre
// guardar el último elemento y cobrar, se reintenta el pago idempotente.
mixin _Coleccion<T extends StatefulWidget> on State<T>, _GuardadoReto<T> {
  RetoSector get reto;
  List<String> get etiquetas;
  final Set<String> marcados = {};
  bool _enviando = false;
  final _control = AppDependencies.jugadorController;

  void _restaurar() {
    for (final i in _control.pasosMapa(reto.id)) {
      if (i >= 0 && i < etiquetas.length) marcados.add(etiquetas[i]);
    }
  }

  @override
  void initState() {
    super.initState();
    _restaurar();
    if (marcados.length == etiquetas.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) guardar(reto);
      });
    }
  }

  Future<void> marcar(String id) async {
    if (_enviando || guardando || marcados.contains(id)) return;
    setState(() => _enviando = true);
    try {
      await _control.guardarPasoMapa(reto.id, etiquetas.indexOf(id));
      if (!mounted) return;
      setState(() {
        _restaurar();
        marcados.add(id);
      });
      if (marcados.length == etiquetas.length) await guardar(reto);
    } catch (_) {
      if (mounted) {
        avisoAlojario(
          context,
          'No se guardó el paso. Toca el elemento para reintentar.',
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }
}

/// Frame 09: descubre los elementos del río.
class DescubreElementosPage extends StatefulWidget {
  const DescubreElementosPage({super.key});
  @override
  State<DescubreElementosPage> createState() => _DescubreElementosPageState();
}

class _DescubreElementosPageState extends State<DescubreElementosPage>
    with _GuardadoReto, _Coleccion {
  final objetos = AppDependencies.catalogo.descubre;
  @override
  RetoSector get reto => RetoSector.descubre;
  @override
  late final List<String> etiquetas = objetos.map((v) => v.$1).toList();

  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: '¡Toca y descubre!',
    guardando: _enviando || guardando,
    subtitulo: 'Hay secretos escondidos en el río',
    children: [
      const Text(
        'RETO 1 DE 4',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: AppColors.azulOscuro,
        ),
      ),
      if (_enviando)
        const LinearProgressIndicator(semanticsLabel: 'Guardando paso'),
      const SizedBox(height: 15),
      CuadriculaAdaptable(
        children: [
          for (final objeto in objetos)
            AlojarioCard(
              onTap: _enviando ? null : () => marcar(objeto.$1),
              color: marcados.contains(objeto.$1)
                  ? AppColors.naturaleza
                  : Colors.white,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(objeto.$2, size: 60, color: AppColors.texto),
                  const SizedBox(height: 11),
                  Text(
                    objeto.$1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                  if (marcados.contains(objeto.$1))
                    const Icon(Icons.check_circle, color: AppColors.azulOscuro),
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: 17),
      Text(
        '¡${marcados.length} DE ${objetos.length}! ${marcados.length == objetos.length ? '¡Bien hecho!' : '¡Sigue explorando!'}',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 18,
          color: AppColors.azulOscuro,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 15),
      if (marcados.length == objetos.length)
        continuar(
          RetoSector.descubre,
          'SIGUIENTE RETO',
          const RecogeYLimpiaPage(),
        ),
    ],
  );
}

/// Frame 10: recoge residuos visualmente, sin tocar la naturaleza.
class RecogeYLimpiaPage extends StatefulWidget {
  const RecogeYLimpiaPage({super.key});
  @override
  State<RecogeYLimpiaPage> createState() => _RecogeYLimpiaPageState();
}

class _RecogeYLimpiaPageState extends State<RecogeYLimpiaPage>
    with _GuardadoReto, _Coleccion {
  final objetos = AppDependencies.catalogo.recoge;
  @override
  RetoSector get reto => RetoSector.recoge;
  @override
  late final List<String> etiquetas = objetos.map((v) => v.$1).toList();

  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: '¡Rescata el río!',
    guardando: _enviando || guardando,
    subtitulo: '¡Recoge la basura antes de que llegue al agua!',
    children: [
      const Text(
        'RETO 2 DE 4',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: AppColors.azulOscuro,
        ),
      ),
      if (_enviando)
        const LinearProgressIndicator(semanticsLabel: 'Guardando paso'),
      const SizedBox(height: 18),
      AlojarioCard(
        color: const Color(0xFFA0E6F7),
        child: Column(
          children: [
            const Icon(Icons.water, size: 95, color: AppColors.azulOscuro),
            const Text(
              '¡Toca cada residuo!',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: AppColors.texto,
              ),
            ),
            const SizedBox(height: 12),
            for (final item in objetos)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AlojarioCard(
                  color: marcados.contains(item.$1)
                      ? AppColors.naturaleza
                      : Colors.white,
                  onTap: _enviando ? null : () => marcar(item.$1),
                  child: Row(
                    children: [
                      Icon(item.$2, color: AppColors.texto, size: 29),
                      const SizedBox(width: 11),
                      Text(
                        item.$1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.texto,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        marcados.contains(item.$1)
                            ? Icons.check_circle
                            : Icons.touch_app,
                        color: AppColors.azulOscuro,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Text(
        '♻ ENCONTRADOS: ${marcados.length} / ${objetos.length}',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: AppColors.azulOscuro,
        ),
      ),
      const SizedBox(height: 15),
      if (marcados.length == objetos.length)
        continuar(
          RetoSector.recoge,
          'SIGUIENTE RETO',
          const AlbumNaturalezaPage(),
        ),
    ],
  );
}

/// Frame 12: álbum coleccionable, incluyendo Nutria por descubrir.
class AlbumNaturalezaPage extends StatefulWidget {
  const AlbumNaturalezaPage({super.key});
  @override
  State<AlbumNaturalezaPage> createState() => _AlbumNaturalezaPageState();
}

class _AlbumNaturalezaPageState extends State<AlbumNaturalezaPage>
    with _GuardadoReto, _Coleccion {
  final criaturas = AppDependencies.catalogo.album;
  @override
  RetoSector get reto => RetoSector.album;
  @override
  late final List<String> etiquetas = criaturas.map((v) => v.$1).toList();

  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: 'Álbum natural',
    guardando: _enviando || guardando,
    subtitulo: '¡Descubre a los amigos del río!',
    children: [
      const Text(
        'RETO 3 DE 4',
        style: TextStyle(
          color: AppColors.azulOscuro,
          fontWeight: FontWeight.w900,
        ),
      ),
      if (_enviando)
        const LinearProgressIndicator(semanticsLabel: 'Guardando paso'),
      const SizedBox(height: 15),
      CuadriculaAdaptable(
        children: [
          for (final c in criaturas)
            AlojarioCard(
              onTap: _enviando ? null : () => marcar(c.$1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 39,
                    backgroundColor: c.$3,
                    child: Icon(c.$2, color: AppColors.texto, size: 46),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    c.$1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppColors.texto,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    marcados.contains(c.$1) ? '✓ DESCUBIERTO' : 'POR DESCUBRIR',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.azulOscuro,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: 18),
      const Text(
        'Cada criatura tiene un superpoder en su ecosistema.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.w800),
      ),
      if (marcados.length == criaturas.length) ...[
        const SizedBox(height: 18),
        continuar(RetoSector.album, '¡ÚLTIMO RETO!', const ComoAyudarPage()),
      ],
    ],
  );
}

/// Frame 11: elección con retroalimentación inmediata.
class ComoAyudarPage extends StatefulWidget {
  const ComoAyudarPage({super.key});
  @override
  State<ComoAyudarPage> createState() => _ComoAyudarPageState();
}

class _ComoAyudarPageState extends State<ComoAyudarPage> with _GuardadoReto {
  int? respuesta;
  final pregunta = AppDependencies.catalogo.ayudaPregunta;
  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: '¿Qué harías tú?',
    guardando: guardando,
    subtitulo: '¡Un guardián toma buenas decisiones!',
    children: [
      const Text(
        'RETO 4 DE 4',
        style: TextStyle(
          color: AppColors.azulOscuro,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 17),
      AlojarioCard(
        color: AppColors.crema,
        child: Column(
          children: [
            const Icon(Icons.recycling, color: AppColors.azulOscuro, size: 85),
            Text(
              pregunta.$1,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                color: AppColors.texto,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              pregunta.$2,
              style: TextStyle(fontSize: 17, color: AppColors.azulOscuro),
            ),
          ],
        ),
      ),
      const SizedBox(height: 19),
      for (final item in AppDependencies.catalogo.ayuda)
        TarjetaAccion(
          titulo: '${item.$1}  ${item.$2}',
          descripcion: respuesta == item.$3
              ? (respuesta == pregunta.$3
                    ? '¡Correcto, cuidas el río!'
                    : '¡Intenta de nuevo!')
              : 'Toca para responder',
          icono: respuesta == item.$3
              ? (respuesta == pregunta.$3 ? Icons.check_circle : Icons.close)
              : Icons.radio_button_unchecked,
          color: respuesta == item.$3 && respuesta == pregunta.$3
              ? AppColors.naturaleza
              : AppColors.fondo,
          onTap: respuesta == pregunta.$3
              ? null
              : () {
                  setState(() => respuesta = item.$3);
                  if (respuesta == pregunta.$3) guardar(RetoSector.ayuda);
                },
        ),
      if (respuesta == pregunta.$3) ...[
        const SizedBox(height: 12),
        continuar(
          RetoSector.ayuda,
          '¡VER MI MISIÓN!',
          const MisionCumplidaPage(),
        ),
      ],
    ],
  );
}

/// Frame 13: premio final de la Zona Sur (+40 una sola vez).
class MisionCumplidaPage extends StatefulWidget {
  const MisionCumplidaPage({super.key});
  @override
  State<MisionCumplidaPage> createState() => _MisionCumplidaPageState();
}

class _MisionCumplidaPageState extends State<MisionCumplidaPage>
    with _GuardadoReto {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && AppDependencies.jugadorController.sectorCompleto) {
        guardar(RetoSector.mision);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final completada = AppDependencies.jugadorController.sectorCompleto;
    return AlojarioPage(
      guardando: guardando,
      titulo: completada ? '¡MISIÓN CUMPLIDA!' : '¡SIGUE EXPLORANDO!',
      subtitulo: completada
          ? '¡El río está más feliz gracias a ti!'
          : 'Completa los 4 retos del sector para ganar el premio.',
      children: [
        const SizedBox(height: 20),
        Center(child: Image.asset('assets/imagenes/goti.png', height: 215)),
        const SizedBox(height: 25),
        AlojarioCard(
          color: AppColors.recompensa,
          child: Column(
            children: [
              Icon(
                completada ? Icons.emoji_events : Icons.lock_outline,
                color: AppColors.texto,
                size: 67,
              ),
              const SizedBox(height: 10),
              Text(
                !completada
                    ? 'RETO INCOMPLETO'
                    : error
                    ? 'No se pudo confirmar el premio.'
                    : resultado?.mensajePremio ?? 'GUARDANDO…',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
            ],
          ),
        ),
        if (error)
          BotonAlojario(
            texto: 'REINTENTAR',
            onPressed: () => guardar(RetoSector.mision),
          ),
        const SizedBox(height: 22),
        BotonAlojario(
          texto: 'VOLVER AL MAPA',
          onPressed: guardando ? null : () => PestanasInicio.volver(context, 1),
        ),
      ],
    );
  }
}
