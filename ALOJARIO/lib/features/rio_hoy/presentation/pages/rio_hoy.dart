import 'package:alojario/core/navigation/navegacion.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/features/explorar/presentation/pages/aventura_pages.dart';
import 'package:alojario/features/explorar/presentation/pages/sector_tebaida.dart';

class RioHoy extends StatefulWidget {
  const RioHoy({super.key});
  @override
  State<RioHoy> createState() => _RioHoyState();
}

class _RioHoyState extends State<RioHoy> {
  bool _actualizando = false;
  String? _error;

  Future<void> _actualizar() async {
    if (_actualizando) return;
    setState(() => _actualizando = true);
    try {
      await AppDependencies.jugadorController.recargar();
      _error = null;
    } catch (error) {
      _error = AppException.mensaje(
        error,
        'No pudimos actualizar los datos del río.',
      );
    } finally {
      if (mounted) setState(() => _actualizando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalogo = AppDependencies.catalogo;
    final hoy = catalogo.hoy;
    return AlojarioPage(
      titulo: '¡El río hoy!',
      barraInferior: true,
      pestanaActiva: 0,
      subtitulo: 'Mira cómo está Loja',
      children: [
        AlojarioCard(
          color: AppColors.crema,
          child: ListTile(
            leading: Icon(Icons.cloud_outlined, color: AppColors.azulOscuro),
            title: Text('Clima de Loja'),
            subtitle: Text(
              hoy?.clima == null
                  ? 'Sin observaciones disponibles.'
                  : '${hoy!.fecha} · ${hoy.clima}',
            ),
          ),
        ),
        if (_actualizando)
          const LinearProgressIndicator()
        else if (AppDependencies.jugadorController.conectadoANube) ...[
          if (_error != null) Text(_error!, textAlign: TextAlign.center),
          TextButton.icon(
            onPressed: _actualizar,
            icon: const Icon(Icons.refresh),
            label: Text(_error == null ? 'Actualizar' : 'Reintentar'),
          ),
        ],
        const SizedBox(height: 18),
        AlojarioCard(
          child: Column(
            children: [
              Icon(Icons.menu_book, color: AppColors.azulOscuro, size: 55),
              Text(
                '¿Sabías que?',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
              SizedBox(height: 8),
              Text(
                AppDependencies.catalogo.datoRio,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.texto),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        BotonAlojario(
          texto: 'ABRIR HISTORIA',
          icono: Icons.history_edu,
          onPressed: () => abrirPagina(context, const ViajeAlPasadoPage()),
        ),
        const SizedBox(height: 18),
        AlojarioCard(
          color: AppColors.naturaleza,
          child: Column(
            children: [
              Text(
                hoy?.reto == null ? 'RETO DEL RÍO' : 'RETO · ${hoy!.fecha}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
              SizedBox(height: 7),
              Text(
                hoy?.reto ?? catalogo.retoRio,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.texto),
              ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        BotonAlojario(
          texto: '¡HACER UNA MISIÓN!',
          icono: Icons.park_outlined,
          onPressed: () => abrirPagina(context, const SectorTebaidaPage()),
        ),
      ],
    );
  }
}
