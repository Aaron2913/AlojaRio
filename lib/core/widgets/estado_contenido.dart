import 'package:flutter/material.dart';
import '../error/app_exception.dart';
import '../theme/app_colors.dart';

enum EstadoVista { carga, vacio, desconectado, error, exito }

/// Los estados se distinguen también por icono y texto para lectores de pantalla.
class EstadoContenido extends StatelessWidget {
  const EstadoContenido(this.estado, this.mensaje, {super.key});
  factory EstadoContenido.fallo(Object? error, String alternativa) {
    final publico = error is AppException ? error : AppException(alternativa);
    return EstadoContenido(
      publico.esConexion ? EstadoVista.desconectado : EstadoVista.error,
      publico.message,
    );
  }
  final EstadoVista estado;
  final String mensaje;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final (icono, titulo, fondo, color) = switch (estado) {
      EstadoVista.carga => (
        Icons.hourglass_top_rounded,
        '',
        AppColors.fondo,
        AppColors.azulOscuro,
      ),
      EstadoVista.vacio => (
        Icons.inbox_outlined,
        '',
        AppColors.fondo,
        AppColors.texto,
      ),
      EstadoVista.desconectado => (
        Icons.wifi_off_rounded,
        'Sin conexión',
        AppColors.crema,
        AppColors.texto,
      ),
      EstadoVista.error => (
        Icons.error_outline,
        'Algo salió mal',
        esquema.errorContainer,
        esquema.onErrorContainer,
      ),
      EstadoVista.exito => (
        Icons.check_circle_outline,
        '',
        const Color(0xFFE2FBF2),
        AppColors.texto,
      ),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (estado == EstadoVista.carga)
              const LinearProgressIndicator()
            else
              Icon(icono, color: color, size: 28),
            const SizedBox(height: 8),
            if (titulo.isNotEmpty)
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            Text(
              mensaje,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, height: 1.35, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
