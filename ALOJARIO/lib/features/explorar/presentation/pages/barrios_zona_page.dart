import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/widgets/personaje_estilo.dart';
import 'package:alojario/features/inicio/presentation/widgets/barra_navegacion.dart';
import '../../barrio_dependencies.dart';
import 'historia_barrio_page.dart';

/// Acercamiento al tocar una zona: fotografías y barrios individuales.
class BarriosZonaPage extends StatelessWidget {
  const BarriosZonaPage({super.key, required this.zonaId});
  final int zonaId;
  String get titulo => switch (zonaId) {
    1 => 'Zona Sur',
    2 => 'Zona Centro',
    _ => 'Zona Norte',
  };
  String get subtitulo => switch (zonaId) {
    1 => 'El Malacatos acompaña huertos, parques y calles.',
    2 => 'Descubre el encuentro de los ríos en la ciudad.',
    _ => 'El Zamora nos lleva por parques y barrios verdes.',
  };
  Color get color => switch (zonaId) {
    1 => AppColors.naturaleza,
    2 => AppColors.recompensa,
    _ => AppColors.juegos,
  };

  @override
  Widget build(BuildContext context) {
    final barrios = BarrioDependencies.obtener.porZona(zonaId);
    final j = AppDependencies.jugadorController.jugador;
    return Scaffold(
      backgroundColor: AppColors.fondo,
      bottomNavigationBar: barraNavegacionRaiz(context, seleccionado: 1),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(17, 8, 17, 28),
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: AppColors.azulOscuro,
                  ),
                ),
                const Spacer(),
                Chip(
                  backgroundColor: Colors.white,
                  side: BorderSide.none,
                  label: Text('${barrios.length} BARRIOS PARA DESCUBRIR'),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: color.withValues(alpha: .20),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '¡ACERCAMIENTO!',
                          style: TextStyle(
                            color: AppColors.azulOscuro,
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          titulo,
                          style: const TextStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.w900,
                            color: AppColors.texto,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          subtitulo,
                          style: const TextStyle(
                            color: AppColors.texto,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PersonajeEstilo(
                    personaje: j?.personaje ?? 'Goti',
                    ancho: 90,
                    alto: 108,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 17),
            const Text(
              '¡ELIGE UN BARRIO!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.texto,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Cada lugar tiene su propia historia y una misión.',
              style: TextStyle(color: AppColors.azulOscuro, fontSize: 14),
            ),
            const SizedBox(height: 15),
            for (int i = 0; i < barrios.length; i++)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: Duration(milliseconds: 420 + i * 115),
                curve: Curves.easeOutCubic,
                builder: (context, v, child) => Opacity(
                  opacity: v,
                  child: Transform.translate(
                    offset: Offset(0, (1 - v) * 24),
                    child: child,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      key: Key('barrio_${barrios[i].id}'),
                      onTap: () => Navigator.push(
                        context,
                        PageRouteBuilder<void>(
                          transitionDuration: const Duration(milliseconds: 500),
                          pageBuilder: (_, a, __) =>
                              HistoriaBarrioPage(barrioId: barrios[i].id),
                          transitionsBuilder: (_, a, __, child) =>
                              FadeTransition(
                                opacity: a,
                                child: ScaleTransition(
                                  scale: Tween<double>(begin: .92, end: 1)
                                      .animate(
                                        CurvedAnimation(
                                          parent: a,
                                          curve: Curves.easeOutBack,
                                        ),
                                      ),
                                  child: child,
                                ),
                              ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Hero(
                            tag: 'foto_${barrios[i].id}',
                            child: Image.asset(
                              barrios[i].foto,
                              height: 142,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(15),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        barrios[i].nombre,
                                        style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.texto,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        barrios[i].resumen,
                                        style: const TextStyle(
                                          color: AppColors.azulOscuro,
                                          fontSize: 13,
                                          height: 1.35,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '🌊 ${barrios[i].rio}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.azulOscuro,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: .35),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: AppColors.texto,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const Text(
              'Fotografías y mapas del periódico urbanístico de Loja (2026).',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: AppColors.azulOscuro),
            ),
          ],
        ),
      ),
    );
  }
}
