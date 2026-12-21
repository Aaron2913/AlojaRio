import 'package:alojario/core/navigation/navegacion.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import '../../domain/entities/palabra_oculta.dart';

import 'tablero_sopa_page.dart';
export 'tablero_sopa_page.dart' show SopaLetrasPage;

class SopaLetrasNivelesPage extends StatefulWidget {
  const SopaLetrasNivelesPage({super.key});

  @override
  State<SopaLetrasNivelesPage> createState() => _SopaLetrasNivelesPageState();
}

class _SopaLetrasNivelesPageState extends State<SopaLetrasNivelesPage> {
  bool _abriendo = false;

  Future<void> _abrir(NivelSopaLetras nivel) async {
    if (_abriendo) return;
    setState(() => _abriendo = true);
    await abrirPagina<void>(context, SopaLetrasPage(nivel: nivel.numero));
    if (mounted) setState(() => _abriendo = false);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppDependencies.jugadorController,
    builder: (context, _) => AlojarioPage(
      titulo: 'Sopa de letras',
      subtitulo: 'Sigue el camino de palabras junto a tu compañero.',
      colorFondo: AppColors.crema,
      pestanaActiva: 2,
      children: [
        MascotaGuia(compacta: true, mensaje: _mensajeProgreso()),
        const SizedBox(height: 18),
        for (final nivel in AppDependencies.catalogo.sopa)
          _TarjetaNivel(
            nivel: nivel,
            onAbrir: () => _abrir(nivel),
            bloqueadaPorApertura: _abriendo,
          ),
      ],
    ),
  );

  String _mensajeProgreso() {
    final control = AppDependencies.jugadorController;
    final completados = AppDependencies.catalogo.sopa
        .where((nivel) => control.completo(nivel.actividadId))
        .length;
    if (completados == 0) return '¡Empecemos por el nivel 1!';
    if (completados == AppDependencies.catalogo.sopa.length) {
      return '¡Excelente! Completaste todo el camino.';
    }
    return '¡Excelente! Ya superaste $completados. ¡Vamos por el siguiente desafío!';
  }
}

class _TarjetaNivel extends StatelessWidget {
  const _TarjetaNivel({
    required this.nivel,
    required this.onAbrir,
    required this.bloqueadaPorApertura,
  });
  final NivelSopaLetras nivel;
  final VoidCallback onAbrir;
  final bool bloqueadaPorApertura;

  @override
  Widget build(BuildContext context) {
    final controller = AppDependencies.jugadorController;
    final desbloqueado = controller.desbloqueado(JuegoNivel.sopa, nivel.numero);
    final completo = controller.completo(nivel.actividadId);
    final disponible = desbloqueado && !completo;
    final premio = controller.premioDisponible(JuegoNivel.sopa, nivel.numero);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: .94, end: 1),
      duration: Duration(milliseconds: 250 + nivel.numero * 60),
      curve: Curves.easeOutBack,
      builder: (_, escala, child) =>
          Transform.scale(scale: escala, child: child),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AlojarioCard(
          color: desbloqueado ? Colors.white : const Color(0xFFE8E8E8),
          onTap: !desbloqueado || bloqueadaPorApertura ? null : onAbrir,
          child: Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: completo
                    ? AppColors.naturaleza
                    : AppColors.fondo,
                child: Icon(
                  completo
                      ? Icons.check_rounded
                      : desbloqueado
                      ? Icons.grid_view_rounded
                      : Icons.lock_outline,
                  color: AppColors.texto,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NIVEL ${nivel.numero} · ${nivel.tamano}×${nivel.tamano}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.texto,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nivel.descripcion,
                      style: const TextStyle(color: AppColors.azulOscuro),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      completo
                          ? '✓ COMPLETADO · Practicar'
                          : disponible
                          ? premio > 0
                                ? 'DISPONIBLE · +$premio 💧'
                                : 'DISPONIBLE · PREMIO COBRADO'
                          : '🔒 Completa el nivel anterior',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.azulOscuro,
                      ),
                    ),
                  ],
                ),
              ),
              if (desbloqueado) const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
