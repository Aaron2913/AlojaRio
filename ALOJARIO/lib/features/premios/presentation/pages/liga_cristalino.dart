import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';

/// Frame 30. Podio de Figma marcado como DEMOSTRACIÓN, sin simular usuarios reales.
class LigaCristalinoPage extends StatelessWidget {
  const LigaCristalinoPage({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppDependencies.jugadorController,
    builder: (context, _) {
      final j = AppDependencies.jugadorController.jugador;
      final puntos = j?.puntosLiga ?? 0;
      const ejemplos = [120, 100, 80];
      final puesto = 1 + ejemplos.where((n) => n > puntos).length;
      return AlojarioPage(
        titulo: 'Liga Río Cristalino',
        barraInferior: true,
        pestanaActiva: 3,
        subtitulo: '¡Compite cuidando el agua!',
        children: [
          AlojarioCard(
            child: Column(
              children: [
                const Text(
                  'LOS MEJORES GUARDIANES',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.azulOscuro,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _puesto('#2', 'Lucía', 100, 117, const Color(0xFFBCEFFD)),
                    const SizedBox(width: 5),
                    _puesto('#1', 'Sofía', 120, 158, AppColors.recompensa),
                    const SizedBox(width: 5),
                    _puesto('#3', 'Valentina', 80, 92, AppColors.juegos),
                  ],
                ),
                const SizedBox(height: 9),
                const Text(
                  'Podio ilustrativo de Figma; no representa jugadores conectados.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.azulOscuro, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 19),
          AlojarioCard(
            color: AppColors.azulOscuro,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.recompensa,
                  radius: 27,
                  child: Text(
                    '#$puesto',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '¡TU PUESTO!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '${j?.nombre ?? 'Guardián'} · $puntos puntos',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const AlojarioCard(
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.naturaleza,
                  child: Icon(Icons.favorite, color: AppColors.texto),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '¡Completa misiones y sube al podio!',
                    style: TextStyle(
                      color: AppColors.texto,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );

  Widget _puesto(
    String puesto,
    String nombre,
    int puntos,
    double alto,
    Color color,
  ) => Expanded(
    child: Column(
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: AppColors.fondo,
          child: const Icon(Icons.star_outline, color: AppColors.azulOscuro),
        ),
        const SizedBox(height: 7),
        Container(
          height: alto,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                puesto,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
              Text(
                nombre,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppColors.texto,
                ),
              ),
              Text(
                '$puntos ★',
                style: const TextStyle(fontSize: 11, color: AppColors.texto),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
