import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';

/// Marcador que palpita únicamente cuando su zona está seleccionada.
class MarcadorZonaAnimado extends StatefulWidget {
  const MarcadorZonaAnimado({
    super.key,
    required this.numero,
    this.nombre,
    required this.color,
    required this.seleccionado,
    required this.onTap,
  });

  final String? nombre;
  final int numero;
  final Color color;
  final bool seleccionado;
  final VoidCallback onTap;

  Widget _conNombre(String nombre) => Semantics(
    button: true,
    label: "Explorar zona $nombre",
    child: GestureDetector(
      key: Key('zona_$numero'),
      onTap: onTap,
      child: AnimatedScale(
        scale: seleccionado ? 1.17 : 1,
        curve: Curves.easeOutBack,
        duration: const Duration(milliseconds: 320),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color, width: 3),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: .25),
                blurRadius: 16,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: color,
                child: Text(
                  '$numero',
                  style: const TextStyle(
                    color: AppColors.texto,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                nombre,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.texto,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  @override
  State<MarcadorZonaAnimado> createState() => _MarcadorZonaAnimadoState();
}

class _MarcadorZonaAnimadoState extends State<MarcadorZonaAnimado>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulso;

  @override
  void initState() {
    super.initState();
    _pulso = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0,
      upperBound: 1,
    );
    if (widget.nombre == null && widget.seleccionado) {
      _pulso.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant MarcadorZonaAnimado oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.nombre == null && widget.seleccionado && !_pulso.isAnimating) {
      _pulso.repeat(reverse: true);
    } else if (widget.nombre != null || !widget.seleccionado) {
      _pulso.stop();
      _pulso.value = 0;
    }
  }

  @override
  void dispose() {
    _pulso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nombre = widget.nombre;
    if (nombre != null) return widget._conNombre(nombre);
    return AnimatedBuilder(
      animation: _pulso,
      builder: (context, child) => Transform.scale(
        scale: widget.seleccionado ? 1 + 0.13 * _pulso.value : 1,
        child: child,
      ),
      child: Material(
        color: widget.color,
        shape: CircleBorder(
          side: BorderSide(
            color: widget.seleccionado ? AppColors.azulOscuro : Colors.white,
            width: widget.seleccionado ? 4 : 3,
          ),
        ),
        elevation: widget.seleccionado ? 7 : 2,
        child: InkWell(
          key: Key('parada_${widget.numero}'),
          customBorder: const CircleBorder(),
          onTap: widget.onTap,
          child: SizedBox(
            width: 62,
            height: 62,
            child: Center(
              child: Text(
                '${widget.numero}',
                style: const TextStyle(
                  fontSize: 23,
                  color: AppColors.texto,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
