import 'package:alojario/core/navigation/navegacion.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import 'package:alojario/core/widgets/personaje_estilo.dart';
import '../../domain/entities/mision_sauces.dart';
import 'nivel_sauces_norte.dart';
export 'nivel_sauces_norte.dart' show NivelSaucesNortePage;

class GuardianesSaucesNortePage extends StatefulWidget {
  const GuardianesSaucesNortePage({super.key, this.pestanaActiva = 1});
  final int pestanaActiva;
  @override
  State<GuardianesSaucesNortePage> createState() =>
      _GuardianesSaucesNortePageState();
}

class _GuardianesSaucesNortePageState extends State<GuardianesSaucesNortePage> {
  bool _abriendo = false;
  bool _disponible(int n) =>
      AppDependencies.jugadorController.desbloqueado(JuegoNivel.sauces, n);
  Future<void> _abrir(MisionSauces m) async {
    if (_abriendo || !_disponible(m.nivel)) return;
    setState(() => _abriendo = true);
    await abrirPagina<void>(context, NivelSaucesNortePage(mision: m));
    if (mounted) setState(() => _abriendo = false);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppDependencies.jugadorController,
    builder: (_, _) => AlojarioPage(
      titulo: 'Guardianes de Sauces Norte',
      subtitulo:
          'El desafío de la lluvia · ilustración educativa, no mapa oficial de riesgo',
      pestanaActiva: widget.pestanaActiva,
      children: [
        const _Escenario(),
        const SizedBox(height: 14),
        AlojarioCard(
          color: AppColors.crema,
          child: Text(
            AppDependencies.catalogo.introSauces,
            style: TextStyle(color: AppColors.texto, height: 1.35),
          ),
        ),
        const SizedBox(height: 14),
        const MascotaGuia(
          compacta: true,
          mensaje: 'Recorre cinco estaciones y aprende a actuar con seguridad.',
        ),
        const SizedBox(height: 16),
        for (final m in AppDependencies.catalogo.sauces)
          _Estacion(
            mision: m,
            disponible: _disponible(m.nivel),
            completada: AppDependencies.jugadorController.completo(
              m.actividadId,
            ),
            onTap: () => _abrir(m),
          ),
      ],
    ),
  );
}

class _Escenario extends StatelessWidget {
  const _Escenario();
  @override
  Widget build(BuildContext context) {
    final mascota =
        AppDependencies.jugadorController.jugador?.personaje ?? 'Goti';
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: .88, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        height: 210,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFCDEEFF), Color(0xFFE4F5D8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          children: [
            const Positioned(
              top: 20,
              left: 25,
              child: Icon(Icons.cloud, size: 55, color: Colors.white),
            ),
            const Positioned(
              top: 58,
              left: 45,
              child: Icon(Icons.water_drop, color: AppColors.azulRio),
            ),
            const Positioned(
              bottom: 30,
              left: 20,
              child: Icon(
                Icons.house_rounded,
                size: 62,
                color: AppColors.recompensa,
              ),
            ),
            const Positioned(
              bottom: 25,
              left: 110,
              child: Icon(
                Icons.directions_bus_rounded,
                size: 46,
                color: AppColors.azulOscuro,
              ),
            ),
            const Positioned(
              bottom: 18,
              right: 12,
              child: Icon(
                Icons.water_rounded,
                size: 88,
                color: AppColors.azulRio,
              ),
            ),
            Positioned(
              right: 92,
              bottom: 18,
              child: PersonajeEstilo(personaje: mascota, ancho: 72, alto: 90),
            ),
            const Positioned(
              left: 10,
              right: 10,
              bottom: 5,
              child: Text(
                'Escenario ilustrativo de calles altas y bajas',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: AppColors.texto),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Estacion extends StatelessWidget {
  const _Estacion({
    required this.mision,
    required this.disponible,
    required this.completada,
    required this.onTap,
  });
  final MisionSauces mision;
  final bool disponible, completada;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AnimatedOpacity(
      opacity: disponible ? 1 : .52,
      duration: const Duration(milliseconds: 250),
      child: AlojarioCard(
        onTap: disponible ? onTap : null,
        child: Row(
          children: [
            CircleAvatar(
              radius: 27,
              backgroundColor: completada
                  ? AppColors.naturaleza
                  : AppColors.fondo,
              child: Icon(
                completada
                    ? Icons.check
                    : disponible
                    ? Icons.location_on
                    : Icons.lock,
                color: AppColors.texto,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ESTACIÓN ${mision.nivel} · ${mision.titulo}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                  Text(
                    completada
                        ? 'COMPLETADO · Practicar'
                        : disponible
                        ? 'DISPONIBLE · +${AppDependencies.jugadorController.premioDisponible(JuegoNivel.sauces, mision.nivel)} 💧'
                        : 'BLOQUEADO',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppColors.azulOscuro,
                    ),
                  ),
                ],
              ),
            ),
            if (disponible) const Icon(Icons.chevron_right),
          ],
        ),
      ),
    ),
  );
}
