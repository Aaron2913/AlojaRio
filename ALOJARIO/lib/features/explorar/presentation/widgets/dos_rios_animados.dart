import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Esquema animado, NO cartografía a escala. Dos recorridos independientes
/// confluyen cerca de la Puerta de la Ciudad y continúan hacia el norte.
class DosRiosAnimados extends StatefulWidget {
  const DosRiosAnimados({super.key, this.zonaActiva});
  final int? zonaActiva;
  @override
  State<DosRiosAnimados> createState() => _DosRiosAnimadosState();
}

class _DosRiosAnimadosState extends State<DosRiosAnimados>
    with SingleTickerProviderStateMixin {
  late final AnimationController _agua;
  @override
  void initState() {
    super.initState();
    _agua = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _agua.stop();
      _agua.value = 0;
    } else if (!_agua.isAnimating) {
      _agua.repeat();
    }
  }

  @override
  void dispose() {
    _agua.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _agua,
    builder: (context, child) => CustomPaint(
      painter: _RiosPainter(_agua.value, widget.zonaActiva),
      child: const SizedBox.expand(),
    ),
  );
}

class _RiosPainter extends CustomPainter {
  _RiosPainter(this.t, this.zona);
  final double t;
  final int? zona;

  @override
  void paint(Canvas canvas, Size s) {
    final r = Rect.fromLTWH(0, 0, s.width, s.height);
    canvas.drawRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDBF8E7), Color(0xFFF0FBFF), Color(0xFFD9F5EA)],
        ).createShader(r),
    );
    // Colinas y árboles decorativos; la imagen sirve de guía didáctica.
    for (int i = 0; i < 10; i++) {
      final x = s.width * (.08 + i * .10);
      final y = s.height * (.10 + (i % 5) * .18);
      canvas.drawCircle(
        Offset(x, y),
        s.width * (.045 + (i % 3) * .008),
        Paint()..color = const Color(0xFF92E3BA).withValues(alpha: .65),
      );
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x, y + s.width * .05),
          width: s.width * .012,
          height: s.width * .09,
        ),
        Paint()..color = const Color(0xFF64AF88).withValues(alpha: .65),
      );
    }
    final m = Path()
      ..moveTo(s.width * .18, s.height * 1.07)
      ..cubicTo(
        s.width * .23,
        s.height * .83,
        s.width * .49,
        s.height * .86,
        s.width * .39,
        s.height * .68,
      )
      ..cubicTo(
        s.width * .26,
        s.height * .49,
        s.width * .32,
        s.height * .37,
        s.width * .50,
        s.height * .29,
      );
    final z = Path()
      ..moveTo(s.width * .88, s.height * .91)
      ..cubicTo(
        s.width * .70,
        s.height * .79,
        s.width * .70,
        s.height * .49,
        s.width * .50,
        s.height * .29,
      );
    final junto = Path()
      ..moveTo(s.width * .50, s.height * .29)
      ..cubicTo(
        s.width * .55,
        s.height * .18,
        s.width * .42,
        s.height * .10,
        s.width * .51,
        -s.height * .05,
      );
    _rio(canvas, m, s.width * .13, const Color(0xFF21BDED));
    _rio(canvas, z, s.width * .115, const Color(0xFF28C4CF));
    _rio(canvas, junto, s.width * .15, const Color(0xFF169FD1));
    _corriente(canvas, m, s.width * .13);
    _corriente(canvas, z, s.width * .115);
    _corriente(canvas, junto, s.width * .15);
    canvas.drawCircle(
      Offset(s.width * .50, s.height * .29),
      s.width * .075,
      Paint()
        ..color = const Color(
          0xFFB7F3FF,
        ).withValues(alpha: .40 + .22 * math.sin(t * math.pi * 2).abs()),
    );
    canvas.drawCircle(
      Offset(s.width * .50, s.height * .29),
      s.width * .034,
      Paint()..color = Colors.white.withValues(alpha: .80),
    );
  }

  void _rio(Canvas c, Path path, double width, Color water) {
    c.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFB3EDFD)
        ..style = PaintingStyle.stroke
        ..strokeWidth = width * 1.40
        ..strokeCap = StrokeCap.round,
    );
    c.drawPath(
      path,
      Paint()
        ..color = water
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
  }

  void _corriente(Canvas c, Path path, double width) {
    final particle = Paint()
      ..color = Colors.white.withValues(alpha: .80)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width * .10;
    for (final metric in path.computeMetrics()) {
      for (int i = 0; i < 16; i++) {
        final pos =
            (i / 16 * metric.length + t * metric.length) % metric.length;
        final tangent = metric.getTangentForOffset(pos);
        if (tangent == null) continue;
        final direction = tangent.vector;
        final len = math.sqrt(
          direction.dx * direction.dx + direction.dy * direction.dy,
        );
        if (len < .01) continue;
        final ux = direction.dx / len, uy = direction.dy / len;
        final p = tangent.position;
        c.drawLine(
          Offset(p.dx - ux * width * .12, p.dy - uy * width * .12),
          Offset(p.dx + ux * width * .12, p.dy + uy * width * .12),
          particle,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RiosPainter old) =>
      old.t != t || old.zona != zona;
}
