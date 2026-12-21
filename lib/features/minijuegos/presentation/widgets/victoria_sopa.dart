import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';

class VictoriaSopa extends StatelessWidget {
  const VictoriaSopa({
    super.key,
    required this.repetir,
    required this.nivel,
    required this.guardando,
    required this.confirmado,
    required this.reintentar,
    required this.volverANiveles,
    this.siguiente,
  });
  final VoidCallback repetir;
  final int nivel;
  final bool guardando;
  final bool confirmado;
  final VoidCallback? reintentar;
  final VoidCallback? volverANiveles;
  final VoidCallback? siguiente;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: .75, end: 1),
    duration: const Duration(milliseconds: 500),
    curve: Curves.elasticOut,
    builder: (_, value, child) => Transform.scale(scale: value, child: child),
    child: AlojarioCard(
      color: AppColors.recompensa,
      child: Column(
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            size: 52,
            color: AppColors.texto,
          ),
          Text(
            '¡NIVEL $nivel SUPERADO!',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.texto,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            guardando
                ? 'Guardando tu avance…'
                : confirmado
                ? 'Avance confirmado en tu perfil'
                : 'Falta confirmar el avance. Revisa tu conexión.',
          ),
          if (reintentar != null) ...[
            const SizedBox(height: 12),
            BotonAlojario(
              texto: 'REINTENTAR GUARDADO',
              icono: Icons.sync_rounded,
              onPressed: reintentar,
            ),
          ],
          if (confirmado)
            TextButton.icon(
              onPressed: repetir,
              icon: const Icon(Icons.replay),
              label: const Text('Volver a jugar'),
            ),
          if (siguiente != null) ...[
            const SizedBox(height: 12),
            BotonAlojario(
              texto: 'SIGUIENTE NIVEL',
              onPressed: guardando ? null : siguiente,
            ),
          ],
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: volverANiveles,
            icon: const Icon(Icons.map_rounded),
            label: const Text('VOLVER A NIVELES'),
          ),
        ],
      ),
    ),
  );
}
