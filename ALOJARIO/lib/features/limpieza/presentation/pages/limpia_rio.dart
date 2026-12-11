import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import 'package:alojario/features/limpieza/presentation/state/limpieza_controller.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';

/// Paisaje animado del río, con tres residuos que flotan y desaparecen.
/// La lógica de residuos permanece en LimpiezaController / RecogerResiduo.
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
  @override
  void initState() {
    super.initState();
    controller = LimpiezaController(nivel: widget.nivel);
    controller.addListener(_actualizar);
    _olas = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    )..repeat();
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

  void _recoger(String id) {
    if (controller.recogido(id)) return;
    controller.recoger(id);
  }

  @override
  Widget build(BuildContext context) {
    final cantidad = controller.puntos;
    return AlojarioPage(
      titulo: '¡Rescatemos el río!',
      pestanaActiva: 2,
      subtitulo: 'Toca la basura y mira cómo el agua vuelve a brillar',
      mostrarSaldo: true,
      children: [
        MascotaGuia(
          compacta: true,
          mensaje: controller.terminado
              ? '¡Lo logramos! ¡El río está mucho más limpio!'
              : '¡Encontré ${controller.objetivo - cantidad} residuos! Tócalos para recogerlos.',
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
          child: SizedBox(
            height: 315,
            child: LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                return Stack(
                  children: [
                    Positioned.fill(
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
                    Positioned(
                      top: 20,
                      right: 18,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          controller.terminado
                              ? '✨ ¡RÍO LIMPIO!'
                              : '🌊 ¡A CUIDARLO!',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: AppColors.azulOscuro,
                          ),
                        ),
                      ),
                    ),
                    _residuo(
                      'botella',
                      'BOTELLA',
                      Icons.water_drop_rounded,
                      left: w * 0.08,
                      top: 161,
                      color: const Color(0xFFFFE49F),
                    ),
                    _residuo(
                      'lata',
                      'LATA',
                      Icons.local_drink_rounded,
                      left: w * 0.42,
                      top: 194,
                      color: const Color(0xFFDBC8FF),
                    ),
                    _residuo(
                      'papel',
                      'PAPEL',
                      Icons.description_rounded,
                      left: w * 0.69,
                      top: 141,
                      color: const Color(0xFFB9F1D9),
                    ),
                    if (controller.objetivo >= 6) ...[
                      _residuo(
                        'botella2',
                        'BOLSA',
                        Icons.shopping_bag,
                        left: w * 0.20,
                        top: 118,
                        color: const Color(0xFFFFC9A9),
                      ),
                      _residuo(
                        'lata2',
                        'LATA',
                        Icons.local_drink,
                        left: w * 0.54,
                        top: 245,
                        color: const Color(0xFFDBC8FF),
                      ),
                      _residuo(
                        'papel2',
                        'ENVOLTURA',
                        Icons.description,
                        left: w * 0.78,
                        top: 205,
                        color: const Color(0xFFB9F1D9),
                      ),
                    ],
                    if (controller.objetivo >= 12)
                      for (int i = 0; i < controller.objetivo - 6; i++)
                        _residuo(
                          const [
                            'vidrio',
                            'tapita',
                            'carton',
                            'vaso',
                            'bolsa',
                            'guante',
                            'envase',
                            'tela',
                            'cable',
                            'cascaron',
                            'metal',
                            'bateria',
                            'juguete',
                          ][i],
                          'RESIDUO',
                          Icons.delete_outline,
                          left: w * (0.08 + (i % 5) * 0.22),
                          top: 105.0 + (i ~/ 5) * 62,
                          color: const Color(0xFFFFD6C7),
                        ),
                    if (controller.terminado)
                      const Center(
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          size: 100,
                          color: Color(0xFFFFD45D),
                        ),
                      ),
                  ],
                );
              },
            ),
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
              controller.terminado
                  ? '🎉 ¡MISIÓN CUMPLIDA! Puedes guardar tu progreso.'
                  : '✨ ¡Ya recogiste $cantidad de 3 residuos! Sigue así.',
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
          BotonAlojario(
            texto:
                '¡GUARDAR MISIÓN! +${ProgressionNiveles.reward(widget.nivel)} 💧',
            onPressed: () async {
              try {
                await AppDependencies.jugadorController.completarReto(
                  'limpia_rio_nivel_${widget.nivel}',
                  premio: ProgressionNiveles.reward(widget.nivel),
                );
                if (context.mounted) Navigator.pop(context);
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No se pudo guardar. Reintenta.'),
                    ),
                  );
                }
              }
            },
          ),
          TextButton(
            onPressed: controller.reiniciar,
            child: const Text('Volver a limpiar'),
          ),
        ],
      ],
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

  Widget _residuo(
    String id,
    String texto,
    IconData icono, {
    required double left,
    required double top,
    required Color color,
  }) {
    final tomado = controller.recogido(id);
    return Positioned(
      left: left,
      top: top,
      child: AnimatedSlide(
        duration: const Duration(milliseconds: 520),
        curve: Curves.easeInBack,
        offset: tomado ? const Offset(0, -1.7) : Offset.zero,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 520),
          scale: tomado ? 0.2 : 1,
          child: AnimatedOpacity(
            duration: const Duration(milliseconds: 520),
            opacity: tomado ? 0 : 1,
            child: Material(
              elevation: 5,
              color: color,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                onTap: tomado ? null : () => _recoger(id),
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: 88,
                  height: 86,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icono, size: 36, color: AppColors.texto),
                      Text(
                        texto,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.texto,
                          fontWeight: FontWeight.w900,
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
