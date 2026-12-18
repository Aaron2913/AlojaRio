import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/features/explorar/presentation/pages/aventura_pages.dart';

/// Frame 31: información educativa y accesos a historia y desafíos.
/// Sin API meteorológica: no presenta temperaturas inventadas como actuales.
class RioHoy extends StatelessWidget {
  const RioHoy({super.key});
  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: '¡El río hoy!',
    barraInferior: true,
    pestanaActiva: 0,
    subtitulo: 'Mira cómo está Loja',
    children: [
      AlojarioCard(
        color: AppColors.crema,
        child: Column(
          children: [
            const Icon(
              Icons.cloud_outlined,
              size: 76,
              color: AppColors.azulOscuro,
            ),
            const SizedBox(height: 8),
            const Text(
              'CLIMA DE LOJA',
              style: TextStyle(
                color: AppColors.texto,
                fontWeight: FontWeight.w900,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '-- °C',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w900,
                color: AppColors.azulOscuro,
              ),
            ),
            const Text(
              'Sin datos de temperatura en tiempo real',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.azulOscuro),
            ),
            const SizedBox(height: 7),
            const Text(
              'Para mostrar el clima actual hace falta conectar una API.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.texto),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      const AlojarioCard(
        child: Column(
          children: [
            Icon(Icons.menu_book, color: AppColors.azulOscuro, size: 55),
            Text(
              '¿Sabías que?',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w900,
                color: AppColors.texto,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Los ríos son importantes para las personas, las plantas y los animales.\n¡El agua es vida!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppColors.texto),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      BotonAlojario(
        texto: 'ABRIR HISTORIA',
        icono: Icons.history_edu,
        onPressed: () => abrirPagina(context, const ViajeAlPasadoPage()),
      ),
      const SizedBox(height: 18),
      const AlojarioCard(
        color: AppColors.naturaleza,
        child: Column(
          children: [
            Text(
              'DESAFÍO DEL DÍA',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: AppColors.texto,
              ),
            ),
            SizedBox(height: 7),
            Text(
              'No arrojes basura al río y cuida los árboles.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.texto),
            ),
          ],
        ),
      ),
      const SizedBox(height: 15),
      BotonAlojario(
        texto: '¡HACER UNA MISIÓN!',
        icono: Icons.park_outlined,
        onPressed: () => abrirPagina(context, const SectorTebaidaPage()),
      ),
    ],
  );
}
