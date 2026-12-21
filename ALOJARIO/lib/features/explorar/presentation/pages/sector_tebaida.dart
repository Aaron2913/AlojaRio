import 'package:alojario/core/navigation/navegacion.dart';
import 'package:flutter/material.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/features/retos/presentation/pages/retos_sector.dart';

/// Frame 08: sectores y sus cuatro retos.
class SectorTebaidaPage extends StatelessWidget {
  const SectorTebaidaPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppDependencies.jugadorController,
    builder: (context, _) => _contenido(context),
  );

  Widget _contenido(BuildContext context) {
    final control = AppDependencies.jugadorController;
    final completos = RetoSector.requisitos
        .where((reto) => control.completo(reto.id))
        .length;
    return AlojarioPage(
      titulo: 'Parque La Tebaida',
      barraInferior: true,
      subtitulo: '¡Este sector necesita tu ayuda!',
      colorFondo: AppColors.crema,
      children: [
        AlojarioCard(
          child: Column(
            children: [
              Image.asset(
                'assets/imagenes/mapa_rio.png',
                height: 173,
                fit: BoxFit.contain,
              ),
              const Text(
                'ZONA SUR · LOJA',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppColors.azulOscuro,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'TU RETO · $completos DE ${RetoSector.requisitos.length}',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: AppColors.texto,
          ),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: completos / RetoSector.requisitos.length,
          minHeight: 11,
          backgroundColor: Colors.white,
          color: AppColors.naturaleza,
        ),
        const SizedBox(height: 20),
        TarjetaAccion(
          titulo: '1 · Conoce el lugar',
          descripcion:
              '¡Toca y descubre! ${control.completo('reto_descubre') ? '✓' : ''}',
          icono: Icons.explore_outlined,
          onTap: () => abrirPagina(context, const DescubreElementosPage()),
        ),
        TarjetaAccion(
          titulo: '2 · Encuentra la basura',
          descripcion:
              '¡Protege nuestro río! ${control.completo('reto_recoge') ? '✓' : ''}',
          icono: Icons.recycling,
          onTap: () => abrirPagina(context, const RecogeYLimpiaPage()),
        ),
        TarjetaAccion(
          titulo: '3 · Busca animalitos',
          descripcion:
              '¡Explora el parque! ${control.completo('reto_album') ? '✓' : ''}',
          icono: Icons.pets,
          onTap: () => abrirPagina(context, const AlbumNaturalezaPage()),
        ),
        TarjetaAccion(
          titulo: '4 · Cómo ayudar',
          descripcion:
              'Toma buenas decisiones ${control.completo('reto_ayuda') ? '✓' : ''}',
          icono: Icons.eco,
          onTap: () => abrirPagina(context, const ComoAyudarPage()),
        ),
        if (completos == RetoSector.requisitos.length) ...[
          const SizedBox(height: 10),
          BotonAlojario(
            texto: '¡MISIÓN CUMPLIDA!',
            onPressed: () => abrirPagina(context, const MisionCumplidaPage()),
          ),
        ],
      ],
    );
  }
}
