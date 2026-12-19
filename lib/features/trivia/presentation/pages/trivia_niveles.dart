import 'package:alojario/features/minijuegos/presentation/widgets/partida.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import 'package:alojario/features/jugador/domain/entities/resultado_actividad.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import 'package:alojario/features/trivia/data/datasources/niveles_local_datasource.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';

/// Frame 14: niveles desbloqueables de la trivia.
class TriviaNivelesPage extends StatelessWidget {
  const TriviaNivelesPage({super.key});
  static const nombres = [
    ('AGUA Y VIDA', '¡A cuidar nuestro río!', Icons.water_drop),
    ('NATURALEZA', 'Animales y plantas', Icons.park),
    ('HISTORIA DE LOJA', 'Descubre el pasado', Icons.history_edu),
    ('GUARDIÁN EXPERTO', '¡El gran reto final!', Icons.emoji_events),
    ('MAESTRO DEL AGUA', 'Conserva y aprende', Icons.workspace_premium),
  ];
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppDependencies.jugadorController,
    builder: (context, _) => AlojarioPage(
      pestanaActiva: 2,
      titulo: 'Trivia del agua',
      subtitulo: '¡Supera los niveles del río!',
      children: [for (int i = 0; i < nombres.length; i++) _tarjeta(context, i)],
    ),
  );

  Widget _tarjeta(BuildContext context, int i) {
    final nivel = i + 1;
    final control = AppDependencies.jugadorController;
    const juego = JuegoNivel.trivia;
    final disponible = control.desbloqueado(juego, nivel);
    final completo = control.completo(juego.actividad(nivel));
    return TarjetaAccion(
      titulo: 'NIVEL 0$nivel · ${nombres[i].$1}',
      descripcion: !disponible
          ? 'Completa el nivel anterior'
          : completo
          ? '✓ Completado · Volver a jugar'
          : '${nombres[i].$2} · +${juego.premio(nivel)} 💧',
      icono: disponible ? nombres[i].$3 : Icons.lock_outline,
      color: i.isEven ? AppColors.fondo : AppColors.recompensa,
      onTap: disponible
          ? () => abrirPagina(context, TriviaNivelPage(nivel: nivel))
          : null,
    );
  }
}

/// Frames 15 y 16: pregunta y retroalimentación positiva.
class TriviaNivelPage extends StatefulWidget {
  const TriviaNivelPage({super.key, required this.nivel});
  final int nivel;
  @override
  State<TriviaNivelPage> createState() => _TriviaNivelPageState();
}

class _TriviaNivelPageState extends State<TriviaNivelPage>
    with PartidaConAvance<TriviaNivelPage> {
  final _respuestas = <int>[];
  bool _error = false;
  int indice = 0;
  int puntos = 0;
  int? elegida;
  bool terminado = false;
  bool verPista = false;
  bool guardando = false;
  ResultadoActividad? resultado;
  late final List<PreguntaNivel> preguntas;
  @override
  void initState() {
    super.initState();
    preguntas = NivelesLocalDataSource.niveles[widget.nivel - 1];
    iniciarAvance(JuegoNivel.trivia, widget.nivel, (estado) {
      final lista = estado['respuestas'];
      if (lista is! List || lista.length > preguntas.length) return;
      for (final (n, i) in lista.indexed) {
        if (i is! int || i < 0 || i >= preguntas[n].opciones.length) break;
        _respuestas.add(i);
        if (i == preguntas[n].correcta) puntos++;
        if (n == preguntas.length - 1) {
          elegida = i;
        } else {
          indice++;
        }
      }
    });
  }

  void responder(int i) {
    if (elegida != null || guardando) return;
    setState(() {
      elegida = i;
      if (i == preguntas[indice].correcta) puntos++;
    });
  }

  Future<void> siguiente() async {
    if (guardando || terminado || elegida == null) return;
    if (_respuestas.length == indice) {
      _respuestas.add(elegida!);
      guardarPaso({'respuestas': _respuestas});
    }
    if (indice == preguntas.length - 1) {
      if (puntos >= 2) {
        setState(() => guardando = true);
        try {
          resultado = await AppDependencies.jugadorController.completarNivel(
            JuegoNivel.trivia,
            widget.nivel,
            puntaje: puntos,
          );
        } catch (_) {
          if (mounted) {
            avisoAlojario(
              context,
              'No se pudo guardar la recompensa. Revisa tu conexión.',
            );
            setState(() {
              guardando = false;
              _error = true;
            });
          }
          return;
        }
        if (mounted) setState(() => guardando = false);
      }
      if (mounted) setState(() => terminado = true);
    } else {
      setState(() {
        indice++;
        elegida = null;
        verPista = false;
      });
    }
  }

  String pista(PreguntaNivel p) {
    // La pista orienta sin revelar la letra de la respuesta correcta.
    final text = p.texto.toLowerCase();
    if (text.contains('agua') || text.contains('grifo')) {
      return 'Piensa en una acción que conserve el agua y la naturaleza.';
    }
    if (text.contains('animal') ||
        text.contains('raíces') ||
        text.contains('árbol')) {
      return 'Recuerda lo que aprendiste sobre los seres vivos del río.';
    }
    if (text.contains('basura') || text.contains('residuo')) {
      return 'Imagina qué sucede si la basura llega al río.';
    }
    return 'Descarta las opciones que puedan hacer daño al río o a sus habitantes.';
  }

  @override
  Widget build(BuildContext context) {
    if (terminado) {
      return LeccionSuperadaPage(
        resultado: resultado,
        nivel: widget.nivel,
        puntos: puntos,
        total: preguntas.length,
        onSalir: puntos >= 2
            ? () => Navigator.pop(context)
            : () => setState(() {
                _respuestas.clear();
                guardarPaso({'respuestas': <int>[]});
                indice = 0;
                puntos = 0;
                elegida = null;
                terminado = false;
                verPista = false;
              }),
      );
    }
    final p = preguntas[indice];
    final respondida = elegida != null;
    final correcta = respondida && elegida == p.correcta;
    return partida(
      iniciada: indice > 0 || respondida,
      guardando: guardando,
      titulo: 'Trivia del agua',
      subtitulo:
          'Elige una respuesta por pregunta. Necesitas dos aciertos para avanzar.',
      children: [
        MascotaGuia(
          compacta: true,
          mensaje: verPista
              ? pista(p)
              : respondida
              ? correcta
                    ? '¡Excelente respuesta!'
                    : p.explicacion
              : '¡Vamos! Lee bien y toca la opción que te parezca correcta.',
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PREGUNTA ${indice + 1} DE ${preguntas.length}',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AppColors.azulOscuro,
              ),
            ),
            Text(
              '⭐ $puntos',
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: AppColors.azulOscuro,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        TweenAnimationBuilder<double>(
          tween: Tween(end: (indice + (respondida ? 1 : 0)) / preguntas.length),
          duration: const Duration(milliseconds: 400),
          builder: (context, valor, child) => LinearProgressIndicator(
            value: valor,
            minHeight: 11,
            color: AppColors.naturaleza,
            backgroundColor: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 330),
          child: AlojarioCard(
            key: ValueKey('${widget.nivel}_$indice'),
            color: AppColors.crema,
            child: Column(
              children: [
                const Icon(
                  Icons.auto_stories_rounded,
                  size: 42,
                  color: AppColors.azulOscuro,
                ),
                const SizedBox(height: 12),
                Text(
                  p.texto,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 21,
                    color: AppColors.texto,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: respondida
                ? null
                : () => setState(() => verPista = !verPista),
            icon: const Icon(Icons.lightbulb_outline_rounded),
            label: Text(verPista ? 'Ocultar pista' : 'Pista de mi compañero'),
          ),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < p.opciones.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 11),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              decoration: BoxDecoration(
                color: respondida && i == p.correcta
                    ? AppColors.naturaleza
                    : respondida && i == elegida
                    ? const Color(0xFFFFD6C7)
                    : Colors.white,
                borderRadius: BorderRadius.circular(21),
                border: Border.all(
                  color: i == elegida ? AppColors.azulRio : Colors.transparent,
                  width: 2,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(21),
                key: Key('opcion_$i'),
                onTap: respondida ? null : () => responder(i),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.fondo,
                        child: Text(
                          String.fromCharCode(65 + i),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.texto,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          p.opciones[i],
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.texto,
                          ),
                        ),
                      ),
                      if (respondida && i == p.correcta)
                        const Icon(Icons.verified, color: AppColors.azulOscuro),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (respondida) ...[
          const SizedBox(height: 9),
          AlojarioCard(
            color: correcta ? AppColors.naturaleza : AppColors.recompensa,
            child: Column(
              children: [
                Text(
                  correcta ? '¡RESPUESTA CORRECTA! 🎉' : '¡APRENDAMOS JUNTOS!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: AppColors.texto,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  p.explicacion,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.texto),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          BotonAlojario(
            texto: guardando
                ? 'GUARDANDO…'
                : _error
                ? 'REINTENTAR GUARDADO'
                : indice == preguntas.length - 1
                ? 'VER MI RESULTADO'
                : 'SIGUIENTE PREGUNTA',
            onPressed: guardando ? null : siguiente,
          ),
        ],
      ],
    );
  }
}

/// Frame 17: resumen de la lección con puntos reales.
class LeccionSuperadaPage extends StatelessWidget {
  const LeccionSuperadaPage({
    super.key,
    required this.resultado,
    required this.nivel,
    required this.puntos,
    required this.total,
    required this.onSalir,
  });
  final int nivel, puntos, total;
  final ResultadoActividad? resultado;
  final VoidCallback onSalir;
  @override
  Widget build(BuildContext context) => AlojarioPage(
    pestanaActiva: 2,
    barraInferior: false,
    titulo: puntos >= 2 ? '¡LECCIÓN SUPERADA!' : '¡SIGUE APRENDIENDO!',
    subtitulo: '¡GUARDIÁN DEL AGUA! · Nivel $nivel',
    children: [
      const Center(
        child: Icon(Icons.auto_awesome, size: 100, color: AppColors.recompensa),
      ),
      MascotaGuia(
        mensaje: puntos >= 2
            ? '¡Superaste este nivel! ¡Vamos por más aventuras!'
            : '¡No te preocupes! Puedes intentarlo otra vez.',
      ),
      const SizedBox(height: 17),
      AlojarioCard(
        child: Row(
          children: [
            _dato('$puntos', 'CORRECTAS'),
            _dato('${(puntos * 100 / total).round()}%', 'ACIERTOS'),
            _dato('+${resultado?.premio ?? 0}', 'GOTITAS'),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text(
        resultado?.mensajePremio ??
            'Necesitas dos respuestas correctas de $total para superar el nivel.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.azulOscuro),
      ),
      const SizedBox(height: 19),
      if (resultado != null)
        AccionesNivel(
          juego: JuegoNivel.trivia,
          nivel: nivel,
          crear: (n) => TriviaNivelPage(nivel: n),
        )
      else ...[
        BotonAlojario(texto: 'VOLVER A INTENTAR', onPressed: onSalir),
        TextButton(
          onPressed: () => Navigator.maybePop(context),
          child: const Text('Volver'),
        ),
      ],
    ],
  );
  Widget _dato(String valor, String titulo) => Expanded(
    child: Column(
      children: [
        Text(
          valor,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: AppColors.texto,
          ),
        ),
        Text(
          titulo,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: AppColors.azulOscuro,
          ),
        ),
      ],
    ),
  );
}
