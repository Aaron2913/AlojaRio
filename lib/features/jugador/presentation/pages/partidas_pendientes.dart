import 'package:flutter/material.dart';
import 'package:alojario/core/widgets/estado_contenido.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import '../state/jugador_controller.dart';

class PartidasPendientesPage extends StatefulWidget {
  const PartidasPendientesPage({super.key, required this.control});
  final JugadorController control;

  @override
  State<PartidasPendientesPage> createState() => _PartidasPendientesPageState();
}

class _PartidasPendientesPageState extends State<PartidasPendientesPage> {
  List<PartidaPendiente> _partidas = const [];
  bool _ocupado = true;
  AppException? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _cargar();
    });
  }

  Future<void> _cargar() async {
    setState(() {
      _ocupado = true;
      _error = null;
    });
    try {
      if (widget.control.conectadoANube ||
          widget.control.errorSincronizacion != null) {
        await widget.control.recargar();
      }
      if (!mounted) return;
      final lista = await widget.control.partidasPendientes();
      if (mounted) setState(() => _partidas = lista);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is AppException
              ? e
              : const AppException('No se pudieron consultar las partidas.'),
        );
      }
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _descartar(PartidaPendiente partida) async {
    if (_ocupado || ModalRoute.of(context)?.isCurrent != true) return;
    final aceptar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('¿Borrar este avance?'),
        content: Text(
          'Volverás a empezar «${partida.titulo}». Este cambio no se puede deshacer. Tus gotitas, compras y logros se conservan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar avance'),
          ),
        ],
      ),
    );
    if (!mounted || aceptar != true || _ocupado) return;
    setState(() => _ocupado = true);
    try {
      await widget.control.descartarPartida(partida);
      if (!mounted) return;
      avisoAlojario(context, 'Se borró el avance de «${partida.titulo}».');
      // El perfil ya se confirmó al borrar. Consultar las marcas de las partidas
      // restantes por si también cambiaron en otro dispositivo.
      try {
        final lista = await widget.control.partidasPendientes();
        if (mounted) setState(() => _partidas = lista);
      } catch (_) {
        if (mounted) {
          setState(
            () => _error = const AppException(
              'Se borró el avance. Vuelve a consultar las partidas restantes.',
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is AppException
              ? e
              : const AppException(
                  'No pudimos confirmar el borrado. Vuelve a consultar las partidas.',
                ),
        );
      }
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: 'Partidas pendientes',
    guardando: _ocupado && _partidas.isNotEmpty,
    subtitulo: 'Elige el avance que quieres borrar para empezar de nuevo.',
    barraInferior: false,
    children: [
      if (_ocupado)
        const EstadoContenido(EstadoVista.carga, 'Consultando partidas…'),
      if (_error != null) ...[
        EstadoContenido.fallo(_error, 'No se pudieron consultar las partidas.'),
        FilledButton(
          onPressed: _ocupado ? null : _cargar,
          child: const Text('Volver a consultar'),
        ),
      ] else ...[
        if (!_ocupado && _partidas.isEmpty)
          const EstadoContenido(
            EstadoVista.vacio,
            'No tienes partidas pendientes.',
          ),
        for (final partida in _partidas)
          ListTile(
            leading: const Icon(Icons.sports_esports_outlined),
            title: Text(partida.titulo),
            trailing: IconButton(
              key: Key('descartar_${partida.id}'),
              tooltip: 'Borrar avance de ${partida.titulo}',
              icon: const Icon(Icons.delete_outline),
              onPressed: _ocupado ? null : () => _descartar(partida),
            ),
          ),
        TextButton.icon(
          onPressed: _ocupado ? null : _cargar,
          icon: const Icon(Icons.refresh),
          label: const Text('Actualizar lista'),
        ),
      ],
    ],
  );
}
