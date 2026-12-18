import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/features/inicio/presentation/widgets/barra_navegacion.dart';
import 'mapa_magico.dart';
import 'historia_zona_page.dart';

/// Entrada alternativa al mismo recorrido de historias del mapa principal.
class Explorar extends StatelessWidget {
  const Explorar({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.fondo,
    bottomNavigationBar: barraNavegacionRaiz(context, seleccionado: 1),
    appBar: AppBar(title: const Text('Explora el río')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.explore, size: 70, color: AppColors.azulOscuro),
        const SizedBox(height: 12),
        const Text(
          '¡Conoce el río jugando!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: AppColors.texto,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Elige una zona, descubre su historia y luego juega.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.azulOscuro),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const MapaMagico()),
          ),
          icon: const Icon(Icons.map),
          label: const Text('ABRIR MAPA MÁGICO'),
        ),
        const SizedBox(height: 20),
        _zona(
          context,
          1,
          '🌿 Zona Sur',
          '4 barrios: El Capulí, La Tebaida y Supermaxi',
          AppColors.naturaleza,
        ),
        _zona(
          context,
          2,
          '🏙️ Zona Centro',
          '3 sectores junto a los dos ríos',
          AppColors.recompensa,
        ),
        _zona(
          context,
          3,
          '🦆 Zona Norte',
          '6 barrios: Jipiro, La Paz, Sauces y más',
          AppColors.juegos,
        ),
      ],
    ),
  );

  Widget _zona(
    BuildContext context,
    int id,
    String titulo,
    String subtitulo,
    Color color,
  ) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    child: ListTile(
      contentPadding: const EdgeInsets.all(14),
      leading: CircleAvatar(
        backgroundColor: color,
        child: Text('$id', style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w900)),
      subtitle: Text(subtitulo),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => HistoriaZonaPage(zonaId: id)),
      ),
    ),
  );
}
