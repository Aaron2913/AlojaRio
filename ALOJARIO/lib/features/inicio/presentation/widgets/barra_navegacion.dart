import 'package:alojario/core/navigation/navegacion.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';

Widget barraNavegacionRaiz(BuildContext context, {required int seleccionado}) =>
    Builder(
      builder: (context) => BarraNavegacion(
        seleccionado: seleccionado,
        onSeleccionar: (indice) => PestanasInicio.volver(context, indice),
      ),
    );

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
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72, maxWidth: 760),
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
                        mainAxisSize: MainAxisSize.min,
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
                          ExcludeSemantics(
                            child: Text(
                              items[indice].texto,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: activo
                                    ? AppColors.azulOscuro
                                    : AppColors.texto,
                                fontSize: 12,
                                fontWeight: activo
                                    ? FontWeight.w900
                                    : FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
