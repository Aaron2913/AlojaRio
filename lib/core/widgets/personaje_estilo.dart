import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';

/// Probador visual: PNG recortados de las prendas sobre la mascota.
/// Cabeza (sombrero / gorro / corona) y mochila se pueden combinar.
class PersonajeEstilo extends StatelessWidget {
  const PersonajeEstilo({
    super.key,
    required this.personaje,
    this.ancho = 74,
    this.alto = 83,
  });
  final String personaje;
  final double ancho, alto;
  static const recursos = <String, String>{
    'sombrero': 'assets/imagenes/outfit_sombrero.png',
    'gorro': 'assets/imagenes/outfit_gorro.png',
    'corona': 'assets/imagenes/outfit_corona.png',
    'mochila': 'assets/imagenes/outfit_mochila.png',
  };
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppDependencies.jugadorController,
    builder: (context, _) {
      final c = AppDependencies.jugadorController;
      final animal = personaje.toLowerCase();
      final mascota = ['goti', 'tuga', 'coli'].contains(animal)
          ? animal
          : 'goti';
      final cabeza = c.accesorioEquipado == 'mochila'
          ? null
          : c.accesorioEquipado;
      final mochila =
          c.accesorioEspalda == 'mochila' || c.accesorioEquipado == 'mochila';
      // Cada compañero tiene la cabeza en una posición distinta de su sprite.
      final capLeft = switch (mascota) {
        'tuga' => .63,
        'coli' => .48,
        _ => .26,
      };
      final capTop = switch (mascota) {
        'tuga' => .30,
        'coli' => .17,
        _ => .08,
      };
      final capWidth = switch (mascota) {
        'tuga' => .39,
        'coli' => .40,
        _ => .51,
      };
      return Semantics(
        label: '$personaje ${cabeza ?? ''} ${mochila ? 'con mochila' : ''}',
        child: SizedBox(
          width: ancho,
          height: alto,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (mochila)
                Positioned(
                  right: ancho * .005,
                  bottom: alto * .15,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 330),
                    child: Image.asset(
                      recursos['mochila']!,
                      key: const ValueKey('mochila'),
                      width: ancho * .37,
                      height: alto * .45,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Image.asset(
                  'assets/imagenes/$mascota.png',
                  width: ancho * (mascota == 'goti' ? 0.84 : 0.95),
                  height: alto * 0.76,
                  fit: BoxFit.contain,
                ),
              ),
              if (cabeza != null && recursos.containsKey(cabeza))
                Positioned(
                  top: alto * capTop,
                  left: ancho * capLeft,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 360),
                    transitionBuilder: (child, a) => ScaleTransition(
                      scale: Tween<double>(begin: .65, end: 1).animate(
                        CurvedAnimation(parent: a, curve: Curves.easeOutBack),
                      ),
                      child: child,
                    ),
                    child: Transform.rotate(
                      angle: mascota == 'tuga' ? -.13 : 0,
                      child: Image.asset(
                        recursos[cabeza]!,
                        key: ValueKey('outfit_$cabeza'),
                        width: ancho * capWidth,
                        height: alto * .24,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}
