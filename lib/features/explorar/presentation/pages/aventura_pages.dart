import 'package:flutter/material.dart';
import 'package:alojario/features/retos/domain/reto_sector.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/features/explorar/presentation/pages/mapa_magico.dart';
import 'package:alojario/features/explorar/presentation/pages/historia_zona_page.dart';
import 'package:alojario/features/retos/presentation/pages/retos_sector.dart';

/// Frame 05: tres caminos para explorar el río.
class ExploraRioPage extends StatelessWidget {
  const ExploraRioPage({super.key});
  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: '¡Vamos al río!',
    barraInferior: true,
    subtitulo: 'Tres formas de ser un guardián del agua',
    children: [
      AlojarioCard(
        color: AppColors.azulRio,
        child: Column(
          children: [
            const Icon(Icons.water, size: 74, color: Colors.white),
            const Text(
              'RÍO MALACATOS',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '¡Conoce, descubre y protege!',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
      const SizedBox(height: 21),
      const Text(
        'ELIGE TU AVENTURA',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w900,
          color: AppColors.texto,
        ),
      ),
      const SizedBox(height: 13),
      TarjetaAccion(
        titulo: 'Conoce tu río',
        descripcion: 'Descubre el agua de Loja · 01',
        icono: Icons.water_drop_outlined,
        color: AppColors.fondo,
        onTap: () => abrirPagina(context, const ViajeAlPasadoPage()),
      ),
      TarjetaAccion(
        titulo: 'Busca la naturaleza',
        descripcion: 'Plantas, peces y aves · 02',
        icono: Icons.park_outlined,
        color: AppColors.naturaleza,
        onTap: () => abrirPagina(context, const ExploraZonasPage()),
      ),
      TarjetaAccion(
        titulo: 'Cuida el agua',
        descripcion: '¡Completa retos y gana! · 03',
        icono: Icons.recycling,
        color: AppColors.recompensa,
        onTap: () => abrirPagina(context, const RetoDelSectorPage()),
      ),
    ],
  );
}

/// Frame 06: tres zonas de descubrimiento.
class ExploraZonasPage extends StatelessWidget {
  const ExploraZonasPage({super.key});
  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: '¿Dónde jugamos?',
    barraInferior: true,
    subtitulo: '¡Cada zona tiene aventuras!',
    children: [
      TarjetaAccion(
        titulo: '01 · ZONA SUR',
        descripcion: 'Río y animalitos · La Tebaida',
        icono: Icons.park,
        color: AppColors.naturaleza,
        onTap: () => abrirPagina(context, const HistoriaZonaPage(zonaId: 1)),
      ),
      TarjetaAccion(
        titulo: '02 · ZONA CENTRO',
        descripcion: 'Historias de Loja',
        icono: Icons.location_city,
        color: AppColors.recompensa,
        onTap: () => abrirPagina(context, const HistoriaZonaPage(zonaId: 2)),
      ),
      TarjetaAccion(
        titulo: '03 · ZONA NORTE',
        descripcion: 'Secretos del agua',
        icono: Icons.water_outlined,
        color: AppColors.juegos,
        onTap: () => abrirPagina(context, const HistoriaZonaPage(zonaId: 3)),
      ),
      const SizedBox(height: 10),
      const AlojarioCard(
        color: AppColors.crema,
        child: Text(
          '🌟 DESCUBRE Y GANA GOTITAS',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.texto),
        ),
      ),
    ],
  );
}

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
          'TU RETO · $completos DE 4',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w900,
            color: AppColors.texto,
          ),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: completos / 4,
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
        if (completos == 4) ...[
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

/// Frame 18: mapa de misiones progresivo (distinto del Mapa Mágico).
class MapaMisionesPage extends StatelessWidget {
  const MapaMisionesPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppDependencies.jugadorController,
    builder: (context, _) => _contenido(context),
  );

  Widget _contenido(BuildContext context) {
    final c = AppDependencies.jugadorController;
    return AlojarioPage(
      titulo: 'Mapa de misiones',
      barraInferior: true,
      subtitulo: '¡Tu camino para cuidar el río!',
      children: [
        AlojarioCard(
          color: AppColors.naturaleza,
          child: Column(
            children: [
              const Icon(Icons.route, size: 100, color: AppColors.texto),
              const SizedBox(height: 8),
              Text(
                c.completo(RetoSector.mision.id)
                    ? '✓ TEBAIDA COMPLETADA'
                    : 'TEBAIDA · EN PROGRESO',
                style: const TextStyle(
                  fontSize: 19,
                  color: AppColors.texto,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text('CENTRO    •    ZONA NORTE'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        TarjetaAccion(
          titulo: 'ZONA SUR · TEBAIDA',
          descripcion: 'Completa los retos del parque',
          icono: Icons.park_outlined,
          onTap: () => abrirPagina(context, const HistoriaZonaPage(zonaId: 1)),
        ),
        TarjetaAccion(
          titulo: 'MAPA MÁGICO',
          descripcion: 'Recorre las tres paradas del río',
          icono: Icons.map_outlined,
          onTap: () => abrirPagina<void>(context, const MapaMagico()),
        ),
        const SizedBox(height: 15),
        const AlojarioCard(
          color: AppColors.crema,
          child: Text(
            '★ SIGUIENTE: EXPLORAR LA ZONA CENTRO',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.texto,
            ),
          ),
        ),
      ],
    );
  }
}

/// Frame 26: misión del sector con tres desafíos de +30.
class RetoDelSectorPage extends StatelessWidget {
  const RetoDelSectorPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppDependencies.jugadorController,
    builder: (context, _) => _contenido(context),
  );

  Widget _contenido(BuildContext context) {
    final c = AppDependencies.jugadorController;
    String premio(RetoSector reto) =>
        c.completo(reto.id) ? 'Completado ✓' : '+${reto.premio} 💧';
    return AlojarioPage(
      titulo: 'Reto del sector',
      barraInferior: true,
      subtitulo: 'Parque La Tebaida',
      children: [
        AlojarioCard(
          color: AppColors.azulRio,
          child: Column(
            children: [
              const Icon(Icons.shield_outlined, color: Colors.white, size: 65),
              const Text(
                '¡GUARDIÁN DEL RÍO!',
                style: TextStyle(
                  fontSize: 24,
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Text(
                '¡Completa 3 misiones!',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        TarjetaAccion(
          titulo: '¡Conoce el río!',
          descripcion: 'Explora sus orillas · ${premio(RetoSector.descubre)}',
          icono: Icons.map,
          onTap: () => abrirPagina(context, const DescubreElementosPage()),
        ),
        TarjetaAccion(
          titulo: '¡Encuentra criaturas!',
          descripcion: 'Descubre la vida · ${premio(RetoSector.album)}',
          icono: Icons.pets,
          onTap: () => abrirPagina(context, const AlbumNaturalezaPage()),
        ),
        TarjetaAccion(
          titulo: '¡Protege el agua!',
          descripcion: 'Una misión ecológica · ${premio(RetoSector.recoge)}',
          icono: Icons.recycling,
          onTap: () => abrirPagina(context, const RecogeYLimpiaPage()),
        ),
        const SizedBox(height: 10),
        const Text(
          '★ COMPLETA Y SUBE DE NIVEL',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: AppColors.azulOscuro,
          ),
        ),
      ],
    );
  }
}

/// Frame 27: recorrido temporal educativo offline (no es un mapa histórico real).
class ViajeAlPasadoPage extends StatefulWidget {
  const ViajeAlPasadoPage({super.key});
  @override
  State<ViajeAlPasadoPage> createState() => _ViajeAlPasadoPageState();
}

class _ViajeAlPasadoPageState extends State<ViajeAlPasadoPage> {
  int indice = 0;
  static const episodios = [
    (
      'ANTES',
      'El río en sus orígenes',
      'Los ríos han sido importantes para la vida y los ecosistemas de nuestra región.',
    ),
    (
      'HISTORIA',
      'Los puentes de Loja',
      'Los puentes conectan distintos sectores de la ciudad y permiten cruzar los cauces.',
    ),
    (
      'HOY',
      'Cuidamos el Malacatos',
      'Podemos proteger el río evitando arrojar residuos y respetando la vegetación.',
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final e = episodios[indice];
    return AlojarioPage(
      titulo: 'Viaje al pasado',
      barraInferior: true,
      subtitulo: '¡Conoce la historia del Malacatos!',
      children: [
        AlojarioCard(
          color: AppColors.azulRio,
          child: Column(
            children: [
              const Icon(Icons.travel_explore, color: Colors.white, size: 85),
              const Text(
                '¡ACTIVA LA MÁQUINA\nDEL TIEMPO!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        AlojarioCard(
          child: Column(
            children: [
              Chip(label: Text(e.$1)),
              const SizedBox(height: 12),
              Text(
                e.$2,
                style: const TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                e.$3,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.azulOscuro,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        BotonAlojario(
          texto: indice == episodios.length - 1
              ? '¡APRENDE VIAJANDO!'
              : 'SIGUIENTE ÉPOCA',
          onPressed: () {
            if (indice == episodios.length - 1) {
              AppDependencies.jugadorController
                  .completarReto('viaje_pasado')
                  .catchError((Object error) {
                    if (context.mounted) {
                      avisoAlojario(context, 'No se guardó el avance.');
                    }
                    return false;
                  });
              avisoAlojario(context, '¡Has conocido tres momentos del río!');
            } else {
              setState(() => indice++);
            }
          },
        ),
      ],
    );
  }
}
