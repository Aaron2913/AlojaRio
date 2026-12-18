import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';

Widget barraNavegacionRaiz(BuildContext context, {required int seleccionado}) {
  return BarraNavegacion(
    seleccionado: seleccionado,
    onSeleccionar: (indice) {
      final jugador = AppDependencies.jugadorController.jugador;
      if (jugador == null) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => Inicio(
            nombre: jugador.nombre,
            personaje: jugador.personaje,
            pestanaInicial: indice,
          ),
        ),
        (_) => false,
      );
    },
  );
}

/// Navegación inferior de 4 destinos, según el frame 04 de Figma.
class BarraNavegacion extends StatelessWidget {
  const BarraNavegacion({
    super.key,
    required this.seleccionado,
    required this.onSeleccionar,
  });
  final int seleccionado;
  final ValueChanged<int> onSeleccionar;

  @override
  Widget build(BuildContext context) {
    const items = <({IconData icono, String texto})>[
      (icono: Icons.home_outlined, texto: 'Inicio'),
      (icono: Icons.map_outlined, texto: 'Mapa'),
      (icono: Icons.sports_esports_outlined, texto: 'Juegos'),
      (icono: Icons.emoji_events_outlined, texto: 'Premios'),
    ];
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.fondo, width: 2)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: List.generate(items.length, (indice) {
              final activo = indice == seleccionado;
              return Expanded(
                child: Semantics(
                  selected: activo,
                  button: true,
                  label: 'Pestaña ${items[indice].texto}',
                  child: InkWell(
                    key: Key('nav_${items[indice].texto.toLowerCase()}'),
                    onTap: () => onSeleccionar(indice),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 230),
                          curve: Curves.easeInOut,
                          width: 58,
                          height: 39,
                          decoration: BoxDecoration(
                            color: activo
                                ? AppColors.fondo
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            items[indice].icono,
                            color: activo
                                ? AppColors.azulOscuro
                                : AppColors.texto,
                            size: 24,
                          ),
                        ),
                        Text(
                          items[indice].texto,
                          style: TextStyle(
                            color: activo
                                ? AppColors.azulOscuro
                                : AppColors.texto,
                            fontSize: 11,
                            fontWeight: activo
                                ? FontWeight.w900
                                : FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
