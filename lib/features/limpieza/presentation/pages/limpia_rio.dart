import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import 'package:alojario/features/limpieza/presentation/state/limpieza_controller.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:alojario/features/jugador/domain/entities/resultado_actividad.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import '../../domain/entities/residuo.dart';

class LimpiaRio extends StatefulWidget {
  const LimpiaRio({super.key, this.nivel = 1});
  final int nivel;
  @override
  State<LimpiaRio> createState() => _LimpiaRioState();
}

class _LimpiaRioState extends State<LimpiaRio>
    with SingleTickerProviderStateMixin {
  late final LimpiezaController controller;
  late final AnimationController _olas;
  bool _guardando = false;
  bool _error = false;
  ResultadoActividad? _resultado;

  @override
  void initState() {
    super.initState();
    controller = LimpiezaController(nivel: widget.nivel);
    controller.addListener(_actualizar);
    _olas = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _olas.stop();
    } else if (!_olas.isAnimating) {
      _olas.repeat();
    }
  }

  void _actualizar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    controller.removeListener(_actualizar);
    controller.dispose();
    _olas.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando || _resultado != null || !controller.terminado) return;
    setState(() {
      _guardando = true;
      _error = false;
    });
    try {
      final resultado = await AppDependencies.jugadorController.completarNivel(
        JuegoNivel.limpieza,
        widget.nivel,
      );
      if (mounted) setState(() => _resultado = resultado);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _confirmarSalida() async {
    if (_guardando) return;
    final salir = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('¿Salir de la partida?'),
        content: const Text(
          'Si sales ahora, tendrás que volver a recoger los residuos de esta partida.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Salir'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('Seguir jugando'),
          ),
        ],
      ),
    );
    if (mounted && salir == true) Navigator.pop(context);
  }

  void _reiniciar() {
    _resultado = null;
    _error = false;
    controller.reiniciar();
    Scrollable.ensureVisible(_tableroKey.currentContext ?? context);
  }

  final _tableroKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final cantidad = controller.puntos;
    const juego = JuegoNivel.limpieza;
    final control = AppDependencies.jugadorController;
    final premio = control.premioDisponible(juego, widget.nivel);
    final estado = _resultado != null
        ? 'Nivel completado'
        : premio == 0
        ? 'Práctica sin premio adicional'
        : '+$premio gotitas';
    final faltan = controller.objetivo - cantidad;
    return PopScope<void>(
      canPop: cantidad == 0 || _resultado != null,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _confirmarSalida();
      },
      child: AlojarioPage(
        barraInferior: false,
        titulo: '¡Rescatemos el río!',
        pestanaActiva: 2,
        subtitulo:
            'Nivel ${widget.nivel} de ${ProgressionNiveles.maximo} · $estado',
        children: [
          MascotaGuia(
            compacta: true,
            mensaje: controller.terminado
                ? '¡Lo logramos! ¡El río está mucho más limpio!'
                : faltan == 1
                ? '¡Solo falta un residuo! Tócalo para recogerlo.'
                : 'Quedan $faltan residuos. Tócalos para recogerlos.',
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              const Text(
                'MISIÓN: CUIDAR EL RÍO',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.azulOscuro,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                '$cantidad / ${controller.objetivo}',
                style: const TextStyle(
                  color: AppColors.azulOscuro,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(end: cantidad / controller.objetivo),
            duration: const Duration(milliseconds: 420),
            builder: (context, val, child) => LinearProgressIndicator(
              value: val,
              color: AppColors.naturaleza,
              minHeight: 12,
              borderRadius: BorderRadius.circular(12),
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            key: _tableroKey,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFFCBF4FF),
              borderRadius: BorderRadius.circular(27),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1C157AB8),
                  blurRadius: 15,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: AnimatedBuilder(
                      animation: _olas,
                      builder: (context, _) => CustomPaint(
                        painter: _PaisajeRio(
                          ola: _olas.value,
                          limpio: controller.terminado,
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 18, 12, 18),
                  child: Column(
                    children: [
                      Chip(
                        avatar: const Icon(Icons.water, size: 20),
                        label: Text(
                          controller.terminado
                              ? '¡RÍO LIMPIO!'
                              : '¡A CUIDARLO!',
                        ),
                      ),
                      const SizedBox(height: 75),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 10,
                        children: [
                          for (final residuo in controller.tablero)
                            _residuo(residuo),
                        ],
                      ),
                    ],
                  ),
                ),
                if (controller.terminado)
                  const Icon(
                    Icons.auto_awesome_rounded,
                    size: 90,
                    color: Color(0xFFFFD45D),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _insignia('Botella', controller.recogido('botella')),
              const SizedBox(width: 7),
              _insignia('Lata', controller.recogido('lata')),
              const SizedBox(width: 7),
              _insignia('Papel', controller.recogido('papel')),
            ],
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: AlojarioCard(
              key: ValueKey(cantidad),
              color: controller.terminado
                  ? AppColors.naturaleza
                  : AppColors.crema,
              child: Text(
                _error
                    ? 'No se pudo confirmar el guardado. Puedes reintentar sin repetir la partida.'
                    : _resultado != null
                    ? '¡Progreso guardado! ${_resultado!.mensajePremio}'
                    : controller.terminado
                    ? '¡Misión cumplida! Guarda tu progreso.'
                    : '¡Ya recogiste $cantidad de ${controller.objetivo} residuos! Sigue así.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
            ),
          ),
          if (controller.terminado) ...[
            const SizedBox(height: 16),
            if (_resultado == null)
              BotonAlojario(
                key: const Key('guardar_limpieza'),
                texto: _guardando
                    ? 'GUARDANDO…'
                    : _error
                    ? 'REINTENTAR'
                    : 'GUARDAR MISIÓN',
                onPressed: _guardando ? null : _guardar,
              )
            else ...[
              if (widget.nivel < ProgressionNiveles.maximo)
                BotonAlojario(
                  texto: 'SIGUIENTE NIVEL',
                  onPressed: () =>
                      Navigator.of(context).pushReplacement<void, void>(
                        MaterialPageRoute(
                          builder: (_) => LimpiaRio(nivel: widget.nivel + 1),
                        ),
                      ),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Volver'),
              ),
            ],
            TextButton(
              onPressed: _guardando ? null : _reiniciar,
              child: const Text('Volver a limpiar'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _insignia(String nombre, bool marcado) => Expanded(
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 3),
      decoration: BoxDecoration(
        color: marcado ? AppColors.naturaleza : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            marcado ? Icons.check_circle : Icons.circle_outlined,
            color: AppColors.azulOscuro,
            size: 25,
          ),
          const SizedBox(height: 5),
          Text(
            nombre,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.texto,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _residuo(Residuo residuo) {
    final tomado = controller.recogido(residuo.id);
    final (icono, color) = switch (residuo.id) {
      'botella' ||
      'botella2' ||
      'envase' => (Icons.water_drop_rounded, const Color(0xFFFFE49F)),
      'lata' ||
      'lata2' ||
      'metal' => (Icons.local_drink_rounded, const Color(0xFFDBC8FF)),
      'papel' ||
      'papel2' ||
      'carton' => (Icons.description_rounded, const Color(0xFFB9F1D9)),
      'bolsa' || 'funda' => (Icons.shopping_bag, const Color(0xFFFFC9A9)),
      _ => (Icons.delete_outline, const Color(0xFFFFD6C7)),
    };
    return ExcludeSemantics(
      excluding: tomado,
      child: IgnorePointer(
        ignoring: tomado,
        child: AnimatedScale(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 320),
          curve: Curves.easeInBack,
          scale: tomado ? 0 : 1,
          child: Material(
            color: color,
            elevation: 4,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              key: ValueKey('residuo_${residuo.id}'),
              onTap: tomado ? null : () => controller.recoger(residuo.id),
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: 80,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 9,
                    horizontal: 4,
                  ),
                  child: Column(
                    children: [
                      Icon(icono, size: 31, color: AppColors.texto),
                      Text(
                        residuo.nombre,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.texto,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PaisajeRio extends CustomPainter {
  const _PaisajeRio({required this.ola, required this.limpio});
  final double ola;
  final bool limpio;
  @override
  void paint(Canvas canvas, Size size) {
    final cielo = Paint()..color = const Color(0xFFD6F9FF);
    canvas.drawRect(Offset.zero & size, cielo);
    final sol = Paint()..color = const Color(0xFFFFDF7F);
    canvas.drawCircle(Offset(size.width * 0.17, 66), 27, sol);
    final monte = Path()
      ..moveTo(0, 180)
      ..lineTo(size.width * 0.22, 91)
      ..lineTo(size.width * 0.45, 175)
      ..lineTo(size.width * 0.74, 100)
      ..lineTo(size.width, 171)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(monte, Paint()..color = const Color(0xFF8EDCC7));
    final rio = Path()..moveTo(0, 174);
    for (double x = 0; x <= size.width + 4; x += 4) {
      rio.lineTo(x, 174 + 12 * math.sin((x / 42) + ola * 2 * math.pi));
    }
    rio
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      rio,
      Paint()
        ..color = limpio ? const Color(0xFF37BDE9) : const Color(0xFF5CBBDC),
    );
    final espuma = Paint()
      ..color = Colors.white.withValues(alpha: 0.68)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    for (int line = 0; line < 4; line++) {
      final trazo = Path();
      final y = 221.0 + line * 23;
      trazo.moveTo(0, y);
      for (double x = 0; x <= size.width + 4; x += 4) {
        trazo.lineTo(x, y + 4 * math.sin(x / 28 + ola * math.pi * 2 + line));
      }
      canvas.drawPath(trazo, espuma);
    }
    final arbol = Paint()..color = const Color(0xFF267A68);
    for (final x in [0.05, 0.9]) {
      canvas.drawRect(
        Rect.fromLTWH(size.width * x, 124, 10, 66),
        Paint()..color = const Color(0xFF826A48),
      );
      canvas.drawCircle(Offset(size.width * x + 5, 120), 28, arbol);
    }
  }

  @override
  bool shouldRepaint(covariant _PaisajeRio old) =>
      ola != old.ola || limpio != old.limpio;
}
