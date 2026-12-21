import 'package:alojario/features/minijuegos/presentation/widgets/partida.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';

/// Vista de retroalimentación de Figma. Se conserva como pantalla reutilizable.
class CasiLoLograsPage extends StatelessWidget {
  const CasiLoLograsPage({super.key});

  @override
  Widget build(BuildContext context) => AlojarioPage(
    pestanaActiva: 2,
    titulo: '¡CASI LO LOGRAS!',
    subtitulo: 'Aprendemos también cuando nos equivocamos.',
    children: [
      const Center(
        child: Icon(
          Icons.psychology_alt_outlined,
          size: 130,
          color: AppColors.azulOscuro,
        ),
      ),
      const SizedBox(height: 18),
      const AlojarioCard(
        color: AppColors.crema,
        child: Text(
          'Las raíces de los árboles ayudan a cuidar el suelo. '
          '¡Sigue aprendiendo!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.texto,
          ),
        ),
      ),
      const SizedBox(height: 22),
      BotonAlojario(
        texto: '¡SEGUIR APRENDIENDO!',
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );
}

/// Mito o verdad: una pregunta por pantalla, con transición, colores y explicación.
/// La recompensa se registra mediante el controlador (sin duplicar premios).
class MitoVerdadPage extends StatefulWidget {
  const MitoVerdadPage({super.key, this.nivel = 1});
  final int nivel;

  @override
  State<MitoVerdadPage> createState() => _MitoVerdadPageState();
}

class _MitoVerdadPageState extends State<MitoVerdadPage>
    with PartidaConAvance<MitoVerdadPage> {
  late final List<(String, bool, String, IconData)> preguntas;

  int indice = 0;
  bool? _respuestaElegida;
  bool _guardando = false;
  bool _terminado = false;
  String _mensajePremio = '';
  String? _errorGuardar;

  @override
  void initState() {
    super.initState();
    preguntas = AppDependencies.catalogo.mitos[widget.nivel - 1];
    iniciarAvance(JuegoNivel.mito, widget.nivel, (estado) {
      final n = estado['pregunta'];
      if (n is int && n >= 0 && n < preguntas.length) indice = n;
    });
  }

  void responder(bool valor) {
    if (_respuestaElegida != null || _guardando || _terminado) return;
    setState(() => _respuestaElegida = valor);
  }

  void _continuar() {
    if (_guardando || _respuestaElegida == null || _terminado) return;
    if (_respuestaElegida != preguntas[indice].$2) {
      setState(() => _respuestaElegida = null);
    } else if (indice < preguntas.length - 1) {
      setState(() {
        indice++;
        _respuestaElegida = null;
      });
      guardarPaso({'pregunta': indice});
    } else {
      _guardarResultado();
    }
  }

  Future<void> _guardarResultado() async {
    if (_guardando) return;
    setState(() {
      _guardando = true;
      _errorGuardar = null;
    });
    try {
      // La base de datos decide si ya se cobró esta actividad.
      final resultado = await AppDependencies.jugadorController.completarNivel(
        JuegoNivel.mito,
        widget.nivel,
      );
      if (!mounted) return;
      setState(() {
        _mensajePremio = resultado.mensajePremio;
        _terminado = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorGuardar =
            'No se pudo guardar tu avance. Comprueba Internet y vuelve a intentar.',
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_terminado) {
      return AlojarioPage(
        barraInferior: false,
        pestanaActiva: 2,
        titulo: '¡MITO O VERDAD SUPERADO!',
        subtitulo: '¡Terminaste las ${preguntas.length} preguntas!',
        children: [
          const Center(
            child: Icon(
              Icons.emoji_events_rounded,
              size: 130,
              color: AppColors.recompensa,
            ),
          ),
          const SizedBox(height: 15),
          MascotaGuia(mensaje: _mensajePremio),
          const SizedBox(height: 22),
          AccionesNivel(
            juego: JuegoNivel.mito,
            nivel: widget.nivel,
            crear: (n) => MitoVerdadPage(nivel: n),
          ),
        ],
      );
    }

    final actual = preguntas[indice];
    final respondida = _respuestaElegida != null;
    final correcta = respondida && _respuestaElegida == actual.$2;
    final progreso = (indice + (correcta ? 1 : 0)) / preguntas.length;

    return partida(
      iniciada: indice > 0 || respondida,
      guardando: _guardando,
      titulo: '¿Mito o verdad?',
      subtitulo: 'Decide si es mito o verdad y lee la explicación.',
      children: [
        MascotaGuia(
          compacta: true,
          mensaje: respondida
              ? (correcta
                    ? '¡Eso es! Sigue descubriendo.'
                    : 'Lee la explicación y vuelve a elegir.')
              : 'Lee con atención y elige lo que creas correcto.',
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 10,
          runSpacing: 6,
          children: [
            Text(
              'PREGUNTA ${indice + 1} DE ${preguntas.length}',
              style: const TextStyle(
                color: AppColors.azulOscuro,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              '${(progreso * 100).round()}%',
              style: const TextStyle(
                color: AppColors.azulOscuro,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        TweenAnimationBuilder<double>(
          tween: Tween(end: progreso),
          duration: const Duration(milliseconds: 450),
          builder: (context, value, _) => LinearProgressIndicator(
            value: value,
            minHeight: 12,
            backgroundColor: Colors.white,
            borderRadius: BorderRadius.circular(14),
            color: AppColors.naturaleza,
          ),
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 480),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final slide =
                Tween<Offset>(
                  begin: const Offset(.18, 0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(position: slide, child: child),
            );
          },
          child: Column(
            key: ValueKey<int>(indice),
            children: [
              AlojarioCard(
                color: AppColors.crema,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 47,
                      backgroundColor: AppColors.fondo,
                      child: Icon(
                        actual.$4,
                        size: 51,
                        color: AppColors.azulOscuro,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      actual.$1,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 23,
                        height: 1.2,
                        color: AppColors.texto,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              _opcion(true, actual.$2, respondida),
              const SizedBox(height: 12),
              _opcion(false, actual.$2, respondida),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: respondida
              ? AlojarioCard(
                  key: ValueKey('respuesta_$indice'),
                  color: correcta
                      ? const Color(0xFFC5F6DE)
                      : const Color(0xFFFFE9BA),
                  child: Column(
                    children: [
                      Text(
                        correcta ? '¡RESPUESTA CORRECTA!' : '¡BUEN INTENTO!',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.texto,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        actual.$3,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.texto,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      if (!_guardando && _errorGuardar == null)
                        FilledButton(
                          onPressed: _continuar,
                          child: Text(
                            !correcta
                                ? 'Intentar de nuevo'
                                : indice == preguntas.length - 1
                                ? 'Completar nivel'
                                : 'Siguiente pregunta',
                          ),
                        ),
                    ],
                  ),
                )
              : const SizedBox(key: ValueKey('sin_respuesta'), height: 7),
        ),
        if (_guardando) ...[
          const SizedBox(height: 12),
          const LinearProgressIndicator(color: AppColors.naturaleza),
          const Text('Guardando tu resultado…'),
        ],
        if (_errorGuardar != null) ...[
          const SizedBox(height: 12),
          AlojarioCard(
            color: AppColors.crema,
            child: Text(
              _errorGuardar!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.texto),
            ),
          ),
          const SizedBox(height: 10),
          BotonAlojario(
            texto: 'REINTENTAR GUARDADO',
            onPressed: _guardarResultado,
          ),
        ],
      ],
    );
  }

  Widget _opcion(bool valor, bool valorCorrecto, bool respondida) {
    final elegida = _respuestaElegida == valor;
    final mostrarCorrecta = respondida && valor == valorCorrecto;
    final color = mostrarCorrecta
        ? const Color(0xFF98EBC6)
        : (elegida && respondida ? const Color(0xFFFFD5AA) : Colors.white);
    return AnimatedScale(
      duration: const Duration(milliseconds: 260),
      scale: elegida ? 1.025 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: mostrarCorrecta
                ? AppColors.naturaleza
                : (elegida ? AppColors.recompensa : AppColors.azulRio),
            width: elegida || mostrarCorrecta ? 3 : 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(19),
            onTap: _guardando || _respuestaElegida != null
                ? null
                : () => responder(valor),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 20),
              child: Row(
                children: [
                  Icon(
                    valor ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    size: 29,
                    color: AppColors.azulOscuro,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Text(
                      valor ? '¡SÍ, ES VERDAD!' : 'NO, ES UN MITO',
                      style: const TextStyle(
                        color: AppColors.texto,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  if (mostrarCorrecta)
                    const Icon(
                      Icons.stars_rounded,
                      color: AppColors.azulOscuro,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
