import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:flutter/material.dart';
import 'package:alojario/features/explorar/presentation/widgets/dos_rios_animados.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'cabecera_aventura.dart';

/// Pestaña Mapa: una actividad principal y opciones secundarias plegables.
/// Reemplaza seis botones amontonados por tarjetas fáciles de tocar.
class TabMapa extends StatefulWidget {
  final JugadorController control;
  const TabMapa({
    required this.control,
    super.key,
    required this.abrirMapa,
    required this.abrirBuscador,
    required this.abrirExplorar,
    required this.abrirZonas,
    required this.abrirMisiones,
    required this.abrirReto,
    required this.abrirRio,
    required this.abrirSur,
    required this.abrirCentro,
    required this.abrirNorte,
  });
  final VoidCallback abrirMapa, abrirBuscador;
  final VoidCallback abrirExplorar;
  final VoidCallback abrirZonas;
  final VoidCallback abrirMisiones;
  final VoidCallback abrirReto;
  final VoidCallback abrirRio;
  final VoidCallback abrirSur, abrirCentro, abrirNorte;

  @override
  State<TabMapa> createState() => _TabMapaState();
}

class _TabMapaState extends State<TabMapa> {
  bool mostrarMasAventuras = false;
  static const _clave = 'mapa_mas_aventuras';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    mostrarMasAventuras =
        PageStorage.maybeOf(context)?.readState(context, identifier: _clave) ==
        true;
  }

  void _alternarAventuras() {
    setState(() => mostrarMasAventuras = !mostrarMasAventuras);
    PageStorage.maybeOf(
      context,
    )?.writeState(context, mostrarMasAventuras, identifier: _clave);
  }

  @override
  Widget build(BuildContext context) {
    String sectores(int zona) {
      final cantidad = widget.control.catalogo.barrios
          .where((b) => b.zonaId == zona)
          .length;
      return switch (cantidad) {
        0 => 'SIN BARRIOS PUBLICADOS',
        1 => '1 SECTOR',
        _ => '$cantidad SECTORES',
      };
    }

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 26),
      children: [
        CabeceraAventura(
          control: widget.control,
          titulo: 'Mapa mágico',
          subtitulo: '¡Sigue el encuentro del Malacatos y el Zamora!',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                key: const Key('abrir_buscador'),
                onPressed: widget.abrirBuscador,
                style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                icon: const Icon(Icons.search),
                label: const Text(
                  'Buscar barrios y juegos',
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 12),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  key: const Key('mapa_infantil_abrir'),
                  onTap: widget.abrirMapa,
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 15),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(30),
                          color: const Color(0xFFE2FBF2),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.water_drop,
                              size: 18,
                              color: AppColors.azulOscuro,
                            ),
                            SizedBox(width: 7),
                            Flexible(
                              child: Text(
                                widget.control.catalogo.resumenMapa,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.azulOscuro,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(19),
                        child: SizedBox(
                          height: 295,
                          width: double.infinity,
                          child: const DosRiosAnimados(),
                        ),
                      ),
                      const SizedBox(height: 7),
                      const Text(
                        'Toca el mapa',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.texto,
                        ),
                      ),
                      const SizedBox(height: 17),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: widget.abrirMapa,
                  icon: const Icon(Icons.touch_app_outlined),
                  label: const Text(
                    '¡ACERCARME A LOS BARRIOS!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: AppColors.texto,
                    backgroundColor: AppColors.azulRio,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(21),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '¿DÓNDE QUIERES JUGAR?',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
              const SizedBox(height: 10),
              _aventura(
                '🌿 ZONA SUR · ${sectores(1)}',
                '¡Ayuda a limpiar el río!',
                const Color(0xFFCBF4E6),
                widget.abrirSur,
                Icons.park_rounded,
              ),
              const SizedBox(height: 9),
              _aventura(
                '🏙️ ZONA CENTRO · ${sectores(2)}',
                'Descubre las historias de Loja',
                const Color(0xFFFFE49B),
                widget.abrirCentro,
                Icons.location_city_rounded,
              ),
              const SizedBox(height: 9),
              _aventura(
                '🦋 ZONA NORTE · ${sectores(3)}',
                'Conoce los secretos del agua',
                const Color(0xFFE4D7FF),
                widget.abrirNorte,
                Icons.nature_people_rounded,
              ),
              const SizedBox(height: 15),
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                child: ListTile(
                  key: const Key('mostrar_mas_aventuras'),
                  title: const Text(
                    'Más aventuras',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                  subtitle: const Text(
                    'Misiones, desafíos y más',
                    style: TextStyle(color: AppColors.azulOscuro),
                  ),
                  trailing: Icon(
                    mostrarMasAventuras
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.azulOscuro,
                  ),
                  onTap: _alternarAventuras,
                ),
              ),
              if (mostrarMasAventuras) ...[
                const SizedBox(height: 10),
                _extra(
                  Icons.map_outlined,
                  'Ver todas las zonas',
                  widget.abrirZonas,
                ),
                _extra(
                  Icons.route_outlined,
                  'Mapa de misiones',
                  widget.abrirMisiones,
                ),
                _extra(
                  Icons.shield_outlined,
                  'Reto del sector',
                  widget.abrirReto,
                ),
                _extra(
                  Icons.explore_outlined,
                  'Guía para explorar',
                  widget.abrirExplorar,
                ),
                _extra(
                  Icons.water_drop_outlined,
                  'Conoce el río',
                  widget.abrirRio,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _aventura(
    String titulo,
    String descripcion,
    Color fondo,
    VoidCallback onTap,
    IconData icono,
  ) => Material(
    borderRadius: BorderRadius.circular(20),
    color: Colors.white,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 55,
              height: 55,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fondo,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(icono, color: AppColors.texto, size: 30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    descripcion,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.azulOscuro,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.azulOscuro,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _extra(IconData icono, String titulo, VoidCallback onTap) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: ListTile(
        leading: Icon(icono, color: AppColors.azulOscuro),
        title: Text(
          titulo,
          style: const TextStyle(
            color: AppColors.texto,
            fontWeight: FontWeight.w800,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    ),
  );
}
