import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/premios/domain/usecases/evaluar_medallas.dart';
import 'cabecera_aventura.dart';

/// Frame 28: medallas y acceso a tienda y liga.
class TabPremios extends StatelessWidget {
  const TabPremios({
    super.key,
    required this.mejorPuntaje,
    required this.misionCompletada,
    required this.abrirTienda,
    required this.abrirLiga,
    required this.abrirPerfil,
  });
  final int mejorPuntaje;
  final bool misionCompletada;
  final VoidCallback abrirTienda;
  final VoidCallback abrirLiga;
  final VoidCallback abrirPerfil;

  @override
  Widget build(BuildContext context) {
    final j = AppDependencies.jugadorController.jugador;
    final medallas = EvaluarMedallas()(
      mejorPuntaje: mejorPuntaje,
      misionCompletada: misionCompletada,
    );
    const descripciones = <String>[
      'Completa la trivia del agua',
      'Consigue tres respuestas correctas',
      'Responde las cinco preguntas correctamente',
      'Completa la misión Limpia el Río',
    ];
    const iconos = <IconData>[
      Icons.water_drop,
      Icons.star,
      Icons.emoji_events,
      Icons.cleaning_services,
    ];
    return ListView(
      children: [
        CabeceraAventura(
          titulo: '¡Hola, explorador!',
          subtitulo: '¡Mira todos tus logros!',
          personaje: j?.personaje,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.crema,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.emoji_events,
                      size: 48,
                      color: AppColors.recompensa,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'GUARDIÁN · NIVEL ${1 + ((j?.estrellas ?? 0) ~/ 3)} ★',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        color: AppColors.texto,
                      ),
                    ),
                    Text(
                      '${j?.gotitas ?? 0} GOTITAS  ·  ${j?.estrellas ?? 0} ESTRELLAS',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.azulOscuro,
                      ),
                    ),
                    if (j?.accesorioEquipado != null)
                      Text(
                        'Accesorio equipado: ${AppDependencies.jugadorController.nombreAccesorio}',
                        style: const TextStyle(color: AppColors.texto),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              const Text(
                'MIS MEDALLAS',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: _FigmaMedalla(
                      'Agua',
                      Icons.water_drop,
                      misionCompletada,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _FigmaMedalla(
                      'Colibrí',
                      Icons.flutter_dash,
                      AppDependencies.jugadorController.completo('reto_album'),
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _FigmaMedalla(
                      'Trucha',
                      Icons.set_meal,
                      (j?.retosCompletados.length ?? 0) >= 4,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: _FigmaMedalla(
                      'Tortuga',
                      Icons.pets,
                      AppDependencies.jugadorController.completo(
                        'mision_zona_sur',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AnimatedScale(
                scale:
                    AppDependencies.jugadorController.completo(
                      'sauces_norte_nivel_5',
                    )
                    ? 1
                    : .97,
                duration: const Duration(milliseconds: 500),
                child: Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.recompensa,
                      child: Icon(Icons.shield_rounded, color: AppColors.texto),
                    ),
                    title: const Text(
                      'Guardián de Sauces Norte',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    subtitle: const Text(
                      'Completa las cinco estaciones de la misión de lluvia.',
                    ),
                    trailing: Icon(
                      AppDependencies.jugadorController.completo(
                            'sauces_norte_nivel_5',
                          )
                          ? Icons.check_circle
                          : Icons.lock_outline,
                      color:
                          AppDependencies.jugadorController.completo(
                            'sauces_norte_nivel_5',
                          )
                          ? AppColors.naturaleza
                          : Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'OTROS LOGROS',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
              const SizedBox(height: 10),
              for (int i = 0; i < medallas.length; i++) ...[
                Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.fondo,
                      child: Icon(iconos[i], color: AppColors.azulOscuro),
                    ),
                    title: Text(
                      medallas[i].nombre,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text(descripciones[i]),
                    trailing: Icon(
                      medallas[i].desbloqueada
                          ? Icons.check_circle
                          : Icons.lock_outline,
                      color: medallas[i].desbloqueada
                          ? AppColors.naturaleza
                          : Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 14),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                child: ListTile(
                  onTap: abrirPerfil,
                  leading: const Icon(
                    Icons.account_circle_outlined,
                    color: AppColors.azulOscuro,
                    size: 34,
                  ),
                  title: const Text(
                    'Mi perfil',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                  subtitle: const Text(
                    'Cambia tu compañero sin perder tu progreso.',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                child: ListTile(
                  onTap: abrirTienda,
                  leading: const Icon(
                    Icons.storefront_outlined,
                    color: AppColors.azulOscuro,
                    size: 34,
                  ),
                  title: const Text(
                    'Tienda de gotitas',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                  subtitle: const Text(
                    'Compra y equipa accesorios con tus gotitas.',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                child: ListTile(
                  onTap: abrirLiga,
                  leading: const Icon(
                    Icons.leaderboard_outlined,
                    color: AppColors.azulOscuro,
                    size: 34,
                  ),
                  title: const Text(
                    'Liga Río Cristalino',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                  subtitle: const Text(
                    'Consulta tus puntos y el podio demostrativo.',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                ),
              ),
              const SizedBox(height: 25),
            ],
          ),
        ),
      ],
    );
  }
}

class _FigmaMedalla extends StatelessWidget {
  const _FigmaMedalla(this.nombre, this.icono, this.ganada);
  final String nombre;
  final IconData icono;
  final bool ganada;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 3),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: ganada ? AppColors.recompensa : AppColors.fondo,
          child: Icon(icono, color: AppColors.texto),
        ),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            nombre,
            style: const TextStyle(
              color: AppColors.texto,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        Text(
          ganada ? '✓' : '🔒',
          style: const TextStyle(color: AppColors.azulOscuro, fontSize: 12),
        ),
      ],
    ),
  );
}
