import 'package:alojario/features/minijuegos/presentation/widgets/partida.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import 'package:alojario/features/trivia/presentation/state/trivia_controller.dart';

/// Trivia clásica: las preguntas siguen viniendo de su caso de uso (Domain).
/// Esta pantalla solo gestiona estado visual, pistas y transiciones.
class Trivia extends StatefulWidget {
  const Trivia({super.key});
  @override
  State<Trivia> createState() => _TriviaState();
}

class _TriviaState extends State<Trivia> with PartidaConAvance<Trivia> {
  final _respuestas = <int>[];
  late final TriviaController controller;
  bool _verPista = false;
  static const pistas = <String>[
    'Piensa en una acción que quite la contaminación, no que la aumente.',
    '¿Cómo evitas que el agua siga saliendo cuando no la usas?',
    'Busca el lugar adecuado para depositar residuos.',
    'Recuerda que muchas plantas y animales necesitan los ríos.',
    'Cuando te cepillas, ¿necesitas el grifo abierto todo el tiempo?',
  ];

  @override
  void initState() {
    super.initState();
    controller = TriviaController(AppDependencies.obtenerPreguntas());
    controller.addListener(_actualizar);
    iniciarAvance(null, 1, (estado) {
      final lista = estado['respuestas'];
      if (lista is! List || lista.length > controller.preguntas.length) return;
      for (final i in lista) {
        if (i is! int || i < 0 || i >= controller.actual!.opciones.length) {
          break;
        }
        _respuestas.add(i);
        controller.responder(i);
        controller.siguiente();
      }
    });
  }

  void _actualizar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    controller.removeListener(_actualizar);
    controller.dispose();
    super.dispose();
  }

  void _siguiente() {
    if (!controller.respondido || controller.terminado) return;
    _respuestas.add(controller.respuestaElegida!);
    guardarPaso({'respuestas': _respuestas});
    setState(() => _verPista = false);
    controller.siguiente();
  }

  void _reiniciar() {
    setState(() => _verPista = false);
    _respuestas.clear();
    guardarPaso({'respuestas': _respuestas});
    controller.reiniciar();
  }

  @override
  Widget build(BuildContext context) {
    final terminado = controller.terminado;
    if (terminado) {
      return partida(
        iniciada: true,
        guardando: false,
        titulo: '¡Trivia terminada!',
        subtitulo: '¡Gracias por aprender a proteger el agua!',
        children: [
          const MascotaGuia(
            mensaje: '¡Cada pregunta te convierte en un mejor guardián!',
          ),
          const SizedBox(height: 18),
          AlojarioCard(
            color: AppColors.crema,
            child: Column(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 85,
                  color: AppColors.recompensa,
                ),
                const SizedBox(height: 8),
                Text(
                  '${controller.puntaje} / ${controller.preguntas.length} ACIERTOS',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                    color: AppColors.texto,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  '¡Lo importante es seguir aprendiendo!',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          BotonAlojario(
            texto: 'GUARDAR RESULTADO Y SALIR',
            onPressed: () => Navigator.pop(context, controller.puntaje),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _reiniciar,
            child: const Text('Volver a jugar'),
          ),
        ],
      );
    }
    final p = controller.actual!;
    final elegida = controller.respuestaElegida;
    final respondida = controller.respondido;
    final correcta = respondida && elegida == p.indiceCorrecto;
    return partida(
      iniciada: controller.preguntaActual > 0 || respondida,
      guardando: false,
      titulo: 'Trivia del agua',
      subtitulo: 'Elige una respuesta y revisa las pistas de tu compañero.',
      children: [
        MascotaGuia(
          compacta: true,
          mensaje: _verPista
              ? pistas[controller.preguntaActual % pistas.length]
              : respondida
              ? correcta
                    ? '¡Muy bien! Elegiste una acción positiva.'
                    : '¡Buen intento! Aprende de cada respuesta.'
              : '¡Piensa con calma! Si necesitas ayuda, toca PISTA.',
        ),
        const SizedBox(height: 17),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'PREGUNTA ${controller.preguntaActual + 1} DE ${controller.preguntas.length}',
              style: const TextStyle(
                color: AppColors.azulOscuro,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              '⭐ ${controller.puntaje}',
              style: const TextStyle(
                color: AppColors.azulOscuro,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(
            end:
                (controller.preguntaActual + (respondida ? 1 : 0)) /
                controller.preguntas.length,
          ),
          duration: const Duration(milliseconds: 410),
          builder: (context, v, child) => LinearProgressIndicator(
            value: v,
            color: AppColors.naturaleza,
            minHeight: 12,
            backgroundColor: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(height: 16),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 330),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.08, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: AlojarioCard(
            key: ValueKey(controller.preguntaActual),
            color: AppColors.crema,
            child: Column(
              children: [
                const Icon(
                  Icons.water_drop_rounded,
                  size: 38,
                  color: AppColors.azulRio,
                ),
                const SizedBox(height: 8),
                Text(
                  p.texto,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 21,
                    height: 1.2,
                    fontWeight: FontWeight.w900,
                    color: AppColors.texto,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: respondida
                ? null
                : () => setState(() => _verPista = !_verPista),
            icon: const Icon(Icons.lightbulb_rounded),
            label: Text(_verPista ? 'Ocultar pista' : '💡 Necesito una pista'),
          ),
        ),
        const SizedBox(height: 10),
        for (int i = 0; i < p.opciones.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              decoration: BoxDecoration(
                color: respondida && i == p.indiceCorrecto
                    ? AppColors.naturaleza
                    : respondida && i == elegida
                    ? const Color(0xFFFFD6C7)
                    : Colors.white,
                borderRadius: BorderRadius.circular(19),
                border: Border.all(
                  color: elegida == i ? AppColors.azulRio : Colors.transparent,
                  width: 2,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(19),
                key: Key('opcion_$i'),
                onTap: respondida ? null : () => controller.responder(i),
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.fondo,
                        child: Text(
                          String.fromCharCode(65 + i),
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            color: AppColors.texto,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          p.opciones[i],
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.texto,
                          ),
                        ),
                      ),
                      if (respondida && i == p.indiceCorrecto)
                        const Icon(
                          Icons.check_circle,
                          color: AppColors.azulOscuro,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (respondida) ...[
          const SizedBox(height: 9),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: AlojarioCard(
              key: ValueKey(correcta),
              color: correcta ? AppColors.naturaleza : AppColors.recompensa,
              child: Text(
                correcta
                    ? '¡Respuesta correcta! 🎉'
                    : 'Ahora conoces la respuesta correcta. ¡Sigue!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.texto,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(height: 15),
          BotonAlojario(
            texto: controller.preguntaActual == controller.preguntas.length - 1
                ? 'VER MIS RESULTADOS'
                : 'SIGUIENTE PREGUNTA',
            onPressed: _siguiente,
          ),
        ],
      ],
    );
  }
}
