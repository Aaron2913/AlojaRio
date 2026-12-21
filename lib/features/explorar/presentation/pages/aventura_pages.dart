import 'package:alojario/core/navigation/navegacion.dart';
import 'sector_tebaida.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/widgets/estado_contenido.dart';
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
        color: AppColors.azulOscuro,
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
          onTap: () => abrirPagina(context, const SectorTebaidaPage()),
        ),
        TarjetaAccion(
          titulo: 'MAPA MÁGICO',
          descripcion: 'Recorre las tres paradas del río',
          icono: Icons.map_outlined,
          onTap: () => abrirPagina<void>(context, const MapaMagico()),
        ),
        const SizedBox(height: 15),
        TarjetaAccion(
          titulo: 'EXPLORAR LA ZONA CENTRO',
          descripcion: 'Conoce los barrios del centro de Loja',
          icono: Icons.location_city_outlined,
          color: AppColors.crema,
          onTap: () => abrirPagina(context, const HistoriaZonaPage(zonaId: 2)),
        ),
      ],
    );
  }
}

/// Acceso directo a los retos del sector.
class RetoDelSectorPage extends StatelessWidget {
  const RetoDelSectorPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: AppDependencies.jugadorController,
    builder: (context, _) => _contenido(context),
  );

  Widget _contenido(BuildContext context) {
    final c = AppDependencies.jugadorController;
    String premio(RetoSector reto) => c.completo(reto.id)
        ? 'Completado ✓'
        : '+${c.catalogo.premio(reto.id)} 💧';
    return AlojarioPage(
      titulo: 'Reto del sector',
      barraInferior: true,
      subtitulo: 'Parque La Tebaida',
      children: [
        AlojarioCard(
          color: AppColors.azulOscuro,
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
              Text(
                '¡Completa los ${RetoSector.requisitos.length} retos!',
                style: const TextStyle(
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
        TarjetaAccion(
          titulo: '¿Cómo puedes ayudar?',
          descripcion: c.completo(RetoSector.ayuda.id)
              ? 'Completado ✓'
              : 'Elige una acción para cuidar el río',
          icono: Icons.eco_outlined,
          onTap: () => abrirPagina(context, const ComoAyudarPage()),
        ),
        if (c.sectorCompleto)
          BotonAlojario(
            texto: '¡VER MI MISIÓN!',
            onPressed: () => abrirPagina(context, const MisionCumplidaPage()),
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

/// Frame 27: recorrido temporal educativo (no es un mapa histórico real).
class ViajeAlPasadoPage extends StatefulWidget {
  const ViajeAlPasadoPage({super.key});
  @override
  State<ViajeAlPasadoPage> createState() => _ViajeAlPasadoPageState();
}

class _ViajeAlPasadoPageState extends State<ViajeAlPasadoPage> {
  int indice = AppDependencies.jugadorController
      .pasosMapa('viaje_pasado')
      .length;
  final episodios = AppDependencies.catalogo.episodios;
  bool _guardando = false;
  bool _confirmado = false;

  Future<void> _avanzar() async {
    if (_guardando) return;
    if (_confirmado) {
      Navigator.maybePop(context);
      return;
    }
    setState(() => _guardando = true);
    try {
      final c = AppDependencies.jugadorController;
      if (indice < episodios.length - 1) {
        await c.guardarPasoMapa('viaje_pasado', indice);
        if (!mounted) return;
        indice = c.completo('viaje_pasado')
            ? indice + 1
            : c.pasosMapa('viaje_pasado').length;
        return;
      }
      await c.completarReto('viaje_pasado');
      if (!mounted) return;
      _confirmado = true;
    } catch (_) {
      if (mounted) {
        avisoAlojario(context, 'No se guardó el avance. Vuelve a intentarlo.');
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final e = episodios[indice];
    return AlojarioPage(
      titulo: 'Viaje al pasado',
      guardando: _guardando,
      barraInferior: true,
      subtitulo: '¡Conoce la historia del Malacatos!',
      children: [
        AlojarioCard(
          color: AppColors.azulOscuro,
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
              if (_confirmado) ...[
                const SizedBox(height: 12),
                const EstadoContenido(
                  EstadoVista.exito,
                  '¡Recorrido guardado!',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 20),
        BotonAlojario(
          texto: _guardando
              ? 'GUARDANDO…'
              : _confirmado
              ? 'VOLVER'
              : indice == episodios.length - 1
              ? '¡APRENDE VIAJANDO!'
              : 'SIGUIENTE ÉPOCA',
          onPressed: _guardando ? null : _avanzar,
        ),
      ],
    );
  }
}
