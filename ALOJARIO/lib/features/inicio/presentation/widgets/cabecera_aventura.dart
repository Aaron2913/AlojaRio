import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/widgets/personaje_estilo.dart';

/// Encabezado compartido: gotitas reales del estado, nunca el 140 del prototipo.
class CabeceraAventura extends StatelessWidget {
  const CabeceraAventura({
    super.key,
    required this.titulo,
    required this.subtitulo,
    this.personaje,
  });
  final String titulo;
  final String subtitulo;
  final String? personaje;

  @override
  Widget build(BuildContext context) {
    final saldo = AppDependencies.jugadorController.gotitas;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  key: const Key('gotitas_contador'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Mis gotitas 💧'),
                      content: Text(
                        'Tienes $saldo gotitas. Completa juegos y misiones por primera vez para ganar recompensas. Puedes gastarlas en la tienda. El valor 140 de Figma es demostrativo.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('ENTENDIDO'),
                        ),
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.water_drop,
                          color: AppColors.azulRio,
                          size: 18,
                        ),
                        const SizedBox(width: 3),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          child: Text(
                            '$saldo',
                            key: ValueKey(saldo),
                            style: const TextStyle(
                              color: AppColors.azulOscuro,
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (!AppDependencies.usarSupabase) ...[
                          const SizedBox(width: 5),
                          const Text(
                            'DEMO',
                            style: TextStyle(
                              fontSize: 9,
                              color: AppColors.azulOscuro,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      style: const TextStyle(
                        color: AppColors.texto,
                        fontSize: 29,
                        fontWeight: FontWeight.w900,
                        height: 1.03,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      subtitulo,
                      style: const TextStyle(
                        color: AppColors.azulOscuro,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              if (personaje != null) ...[
                const SizedBox(width: 7),
                PersonajeEstilo(personaje: personaje!, ancho: 70, alto: 76),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
