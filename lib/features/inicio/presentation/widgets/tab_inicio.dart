import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'cabecera_aventura.dart';

class TabInicio extends StatelessWidget {
  final JugadorController control;
  const TabInicio({
    required this.control,
    super.key,
    required this.nombre,
    required this.personaje,
    required this.completadas,
    required this.nivel,
    required this.irMapa,
    required this.irJuegos,
    required this.irPremios,
    required this.jugarMision,
    required this.irRioHoy,
  });
  final String nombre;
  final String personaje;
  final int completadas, nivel;
  final VoidCallback irMapa, irJuegos, irPremios, jugarMision, irRioHoy;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        CabeceraAventura(
          control: control,
          titulo: '¡Hola, guardián!',
          subtitulo: '¡Hola, $nombre! ¿Listo para tu misión de hoy?',
          personaje: personaje,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _MisionDestacada(onJugar: jugarMision, onRioHoy: irRioHoy),
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 17,
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 27,
                      backgroundColor: AppColors.recompensa,
                      child: Icon(
                        Icons.emoji_events_outlined,
                        color: AppColors.texto,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PROGRESO DEL GUARDIÁN',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: AppColors.azulOscuro,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$completadas actividades completadas · Nivel $nivel',
                            style: const TextStyle(
                              color: AppColors.texto,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TweenAnimationBuilder<double>(
                            duration: const Duration(milliseconds: 500),
                            tween: Tween(begin: 0, end: (completadas % 3) / 3),
                            builder: (context, value, _) => ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: value,
                                backgroundColor: AppColors.fondo,
                                valueColor: const AlwaysStoppedAnimation(
                                  AppColors.naturaleza,
                                ),
                                minHeight: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                '¿QUÉ HACEMOS HOY?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Acceso(
                      icono: Icons.map_outlined,
                      titulo: 'EXPLORA',
                      color: AppColors.naturaleza,
                      onTap: irMapa,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: _Acceso(
                      icono: Icons.sports_esports_outlined,
                      titulo: 'JUEGOS',
                      color: AppColors.recompensa,
                      onTap: irJuegos,
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: _Acceso(
                      icono: Icons.star_outline,
                      titulo: 'PREMIOS',
                      color: AppColors.juegos,
                      onTap: irPremios,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }
}

class _Acceso extends StatelessWidget {
  const _Acceso({
    required this.icono,
    required this.titulo,
    required this.color,
    required this.onTap,
  });
  final IconData icono;
  final String titulo;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(21),
    child: InkWell(
      borderRadius: BorderRadius.circular(21),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        child: Column(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color,
              child: Icon(icono, color: AppColors.texto, size: 27),
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                titulo,
                style: const TextStyle(
                  color: AppColors.texto,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Río y colinas mediante dibujo nativo, sin imágenes remotas.
class _RioPintado extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    void area(Color color, List<Offset> puntos) {
      final path = Path()..moveTo(puntos.first.dx, puntos.first.dy);
      for (final p in puntos.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      path.close();
      canvas.drawPath(path, Paint()..color = color);
    }

    canvas.drawCircle(
      Offset(w * .80, h * .36),
      h * .11,
      Paint()..color = const Color(0xFFFFE087),
    );
    area(const Color(0xFFB7F0D1), [
      Offset(0, h * .79),
      Offset(w * .25, h * .30),
      Offset(w * .53, h * .84),
      Offset(w * .75, h * .56),
      Offset(w, h * .84),
      Offset(w, h),
      Offset(0, h),
    ]);
    area(const Color(0xFF71DDB6), [
      Offset(0, h * .98),
      Offset(w * .36, h * .62),
      Offset(w * .55, h * .90),
      Offset(w * .78, h * .72),
      Offset(w, h * .90),
      Offset(w, h),
      Offset(0, h),
    ]);
    final rio = Path()
      ..moveTo(0, h * .83)
      ..quadraticBezierTo(w * .25, h * .62, w * .45, h * .86)
      ..quadraticBezierTo(w * .58, h * .98, w, h * .89)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(rio, Paint()..color = const Color(0xFF63D7FA));
    area(const Color(0xFF21AD86), [
      Offset(w * .45, h * .99),
      Offset(w * .81, h * .84),
      Offset(w, h * .91),
      Offset(w, h),
      Offset(w * .45, h),
    ]);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MisionDestacada extends StatelessWidget {
  const _MisionDestacada({required this.onJugar, required this.onRioHoy});
  final VoidCallback onJugar;
  final VoidCallback onRioHoy;
  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 254),
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.azulRio,
      borderRadius: BorderRadius.circular(27),
    ),
    child: Stack(
      children: [
        const Positioned(
          right: -67,
          top: -55,
          child: CircleAvatar(radius: 130, backgroundColor: Color(0xFF35C8F4)),
        ),
        Positioned(
          bottom: 0,
          left: 8,
          right: 8,
          height: 132,
          child: CustomPaint(painter: _RioPintado()),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    const Text(
                      'MISIÓN DEL RÍO',
                      style: TextStyle(
                        color: AppColors.texto,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Material(
                      color: AppColors.crema,
                      borderRadius: BorderRadius.circular(17),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(17),
                        onTap: onRioHoy,
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'LOJA',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: AppColors.azulOscuro,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Ver río',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.texto,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                '¡Salvemos\nel río!',
                style: TextStyle(
                  color: AppColors.texto,
                  fontSize: 33,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 30),
              FilledButton.icon(
                onPressed: onJugar,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.recompensa,
                  foregroundColor: AppColors.texto,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text(
                  '¡JUGAR!',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
