import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/features/inicio/presentation/widgets/barra_navegacion.dart';
import '../widgets/dos_rios_animados.dart';
import 'barrios_zona_page.dart';

/// Mapa esquemático de la unión Malacatos + Zamora, con tres puertas de entrada.
/// Al pulsar cualquier parte del recorrido se acerca a la zona correspondiente.
class MapaMagico extends StatefulWidget {
  const MapaMagico({super.key});
  @override
  State<MapaMagico> createState() => _MapaMagicoState();
}

class _MapaMagicoState extends State<MapaMagico> {
  int? _zona;
  bool _abriendo = false;
  Future<void> _abrir(int zona) async {
    if (_abriendo) return;
    setState(() {
      _zona = zona;
      _abriendo = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 360));
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 650),
        reverseTransitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, a, _) => BarriosZonaPage(zonaId: zona),
        transitionsBuilder: (_, a, _, child) => FadeTransition(
          opacity: a,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: .76,
              end: 1,
            ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),
    );
    if (mounted) {
      setState(() {
        _abriendo = false;
      });
    }
  }

  Widget _marca(int zona, String nombre, Color color) => GestureDetector(
    key: Key('zona_$zona'),
    onTap: () => _abrir(zona),
    child: AnimatedScale(
      scale: _zona == zona ? 1.17 : 1,
      curve: Curves.easeOutBack,
      duration: const Duration(milliseconds: 320),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: color, width: 3),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: .25),
              blurRadius: 16,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: color,
              child: Text(
                '$zona',
                style: const TextStyle(
                  color: AppColors.texto,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Text(
              nombre,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.texto,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.fondo,
    bottomNavigationBar: barraNavegacionRaiz(context, seleccionado: 1),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(17, 8, 17, 30),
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
              const Chip(
                label: Text('13 BARRIOS · 2 RÍOS'),
                backgroundColor: Colors.white,
                side: BorderSide.none,
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            '¡El mapa está vivo!',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.w900,
              color: AppColors.texto,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Toca el mapa',
            style: TextStyle(color: AppColors.azulOscuro, fontSize: 16),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: SizedBox(
              height: 500,
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth, h = c.maxHeight;
                  return GestureDetector(
                    onTapDown: (d) {
                      final y = d.localPosition.dy / h;
                      _abrir(
                        y > .66
                            ? 1
                            : y > .32
                            ? 2
                            : 3,
                      );
                    },
                    child: Stack(
                      children: [
                        DosRiosAnimados(zonaActiva: _zona),
                        Positioned(
                          left: w * .04,
                          bottom: h * .13,
                          child: _marca(1, 'SUR', AppColors.naturaleza),
                        ),
                        Positioned(
                          right: w * .045,
                          top: h * .46,
                          child: _marca(2, 'CENTRO', AppColors.recompensa),
                        ),
                        Positioned(
                          left: w * .04,
                          top: h * .09,
                          child: _marca(3, 'NORTE', AppColors.juegos),
                        ),
                        Positioned(
                          bottom: 8,
                          left: 12,
                          child: _etiqueta(
                            'RÍO MALACATOS',
                            const Color(0xFF078DC4),
                          ),
                        ),
                        Positioned(
                          bottom: 80,
                          right: 6,
                          child: _etiqueta(
                            'RÍO ZAMORA',
                            const Color(0xFF008E93),
                          ),
                        ),
                        Positioned(
                          top: h * .25,
                          right: 4,
                          child: _etiqueta(
                            'UNIÓN DE LOS RÍOS',
                            AppColors.azulOscuro,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'El Malacatos y el Zamora se encuentran cerca de la Puerta de la Ciudad. ¡Descubre los barrios que cuidan sus orillas!',
            style: TextStyle(color: AppColors.texto, fontSize: 15, height: 1.4),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(child: _botonZona(1, 'SUR', AppColors.naturaleza)),
              const SizedBox(width: 8),
              Expanded(child: _botonZona(2, 'CENTRO', AppColors.recompensa)),
              const SizedBox(width: 8),
              Expanded(child: _botonZona(3, 'NORTE', AppColors.juegos)),
            ],
          ),
          const SizedBox(height: 9),
          const Text(
            'Mapa educativo ilustrado: no representa distancias ni posiciones exactas.',
            style: TextStyle(color: AppColors.azulOscuro, fontSize: 11),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
  Widget _etiqueta(String texto, Color c) => IgnorePointer(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        texto,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: c),
      ),
    ),
  );
  Widget _botonZona(int id, String t, Color color) => FilledButton(
    onPressed: () => _abrir(id),
    style: FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: AppColors.texto,
      padding: const EdgeInsets.symmetric(vertical: 14),
    ),
    child: Text(
      t,
      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
    ),
  );
}
