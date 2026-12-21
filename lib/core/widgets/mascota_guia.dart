import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/personaje_estilo.dart';

/// Presentación: mascota seleccionada + burbuja de ayuda.
/// El estado del jugador sigue en JugadorController / Supabase.
class MascotaGuia extends StatefulWidget {
  const MascotaGuia({super.key, required this.mensaje, this.compacta = false});
  final String mensaje;
  final bool compacta;

  @override
  State<MascotaGuia> createState() => _MascotaGuiaState();
}

class _MascotaGuiaState extends State<MascotaGuia>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flotar;
  @override
  void initState() {
    super.initState();
    _flotar = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _flotar.stop();
      _flotar.value = 0;
    } else if (!_flotar.isAnimating) {
      _flotar.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _flotar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elegido =
        AppDependencies.jugadorController.jugador?.personaje ?? 'Goti';
    return Semantics(
      excludeSemantics: true,
      label: '$elegido te acompaña: ${widget.mensaje}',
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _flotar,
            builder: (context, child) => Transform.translate(
              offset: Offset(0, -5 * _flotar.value),
              child: child,
            ),
            child: PersonajeEstilo(
              personaje: elegido,
              ancho: widget.compacta ? 78 : 95,
              alto: widget.compacta ? 84 : 105,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              child: Container(
                key: ValueKey(widget.mensaje),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(21),
                  border: Border.all(
                    color: AppColors.azulRio.withValues(alpha: 0.25),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '¡$elegido te acompaña!',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.azulOscuro,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.mensaje,
                      style: const TextStyle(
                        fontSize: 14,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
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
    );
  }
}
