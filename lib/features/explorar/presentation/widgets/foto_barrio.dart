import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import '../../domain/entities/barrio.dart';

class FotoBarrio extends StatefulWidget {
  const FotoBarrio(
    this.barrio, {
    super.key,
    required this.height,
    this.width = double.infinity,
    this.descargar = AppDependencies.descargarFoto,
  });

  final Barrio barrio;
  final double height, width;
  final Future<Uint8List> Function(Barrio) descargar;

  @override
  State<FotoBarrio> createState() => _FotoBarrioState();
}

class _FotoBarrioState extends State<FotoBarrio> {
  Future<Uint8List>? _carga;

  @override
  void didUpdateWidget(FotoBarrio oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.barrio.foto != widget.barrio.foto ||
        oldWidget.descargar != widget.descargar) {
      _carga = null;
    }
  }

  Widget _alternativa({bool reintentar = false}) {
    if (!reintentar) {
      return const Center(
        child: Icon(
          Icons.landscape_outlined,
          size: 38,
          color: AppColors.azulOscuro,
          semanticLabel: 'Foto no disponible',
        ),
      );
    }
    void repetir() => setState(() => _carga = null);
    const icono = Icon(Icons.refresh_rounded, color: AppColors.azulOscuro);
    return Material(
      type: MaterialType.transparency,
      child: Center(
        child: widget.height < 100
            ? IconButton(
                tooltip: 'Reintentar foto de ${widget.barrio.nombre}',
                onPressed: repetir,
                icon: icono,
              )
            : TextButton.icon(
                onPressed: repetir,
                icon: icono,
                label: const Text('No se cargó la foto. Reintentar'),
              ),
      ),
    );
  }

  Widget _imagen() {
    final barrio = widget.barrio;
    final ruta = barrio.foto;
    if (ruta == null) return _alternativa();
    if (!AppDependencies.usarSupabase &&
        ruta == 'assets/imagenes/barrios/${barrio.id}.jpg') {
      return Image.asset(
        ruta,
        fit: BoxFit.cover,
        semanticLabel: barrio.nombre,
        errorBuilder: (_, _, _) => _alternativa(),
      );
    }
    if (!Barrio.rutaValida(barrio.id, ruta)) return _alternativa();
    _carga ??= Future.sync(() => widget.descargar(barrio));
    return FutureBuilder<Uint8List>(
      future: _carga,
      builder: (context, estado) {
        if (estado.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }
        if (!estado.hasData) return _alternativa(reintentar: true);
        return Image.memory(
          estado.requireData,
          fit: BoxFit.cover,
          semanticLabel: barrio.nombre,
          errorBuilder: (_, _, _) => _alternativa(reintentar: true),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.width,
    height: widget.height,
    child: ColoredBox(color: const Color(0xFFDDF5FF), child: _imagen()),
  );
}
