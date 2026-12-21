import 'package:flutter/material.dart';
import 'package:alojario/core/navigation/navegacion.dart';
import 'package:alojario/core/network/sesion_juego.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/gradient_background.dart';

Future<void> confirmarSalida(BuildContext context, SesionJuego sesion) async {
  if (!rutaActiva(context)) return;
  final acceso = sesion.generacion;
  final aceptar = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: const Text('¿Cerrar la sesión de invitado?'),
      content: const Text(
        'Si sales, no podrás volver a abrir este perfil anónimo. Perderás el acceso a tus gotitas, compras y avances. Para seguir jugando más tarde, cierra la aplicación sin cerrar sesión.',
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
          child: const Text('Cerrar sesión'),
        ),
      ],
    ),
  );
  if (aceptar == true && context.mounted && acceso == sesion.generacion) {
    await sesion.salir();
  }
}

class AccesoJuegoPage extends StatelessWidget {
  const AccesoJuegoPage({super.key, required this.sesion});
  final SesionJuego sesion;

  @override
  Widget build(BuildContext context) {
    final estado = sesion.value;
    final titulo = switch (estado) {
      EstadoAcceso.sinCuenta => 'Guardianes del Agua de Loja',
      EstadoAcceso.cerrado => 'Sesión cerrada',
      EstadoAcceso.cerrando => 'Cerrando sesión…',
      EstadoAcceso.entrando => 'Preparando tu sesión…',
      EstadoAcceso.sinConfirmar => 'No se pudo confirmar el cierre',
      _ => 'Sesión interrumpida',
    };
    final aviso = switch (estado) {
      EstadoAcceso.sinConfirmar =>
        'El juego está bloqueado en este dispositivo. No pudimos verificar el cierre en el servidor.',
      EstadoAcceso.interrumpido when sesion.haySesion =>
        'Comprueba tu conexión y vuelve a validar la sesión de este dispositivo.',
      EstadoAcceso.interrumpido =>
        'Ya no hay una sesión disponible. Si entras como invitado, empezarás con un perfil nuevo.',
      EstadoAcceso.cerrado =>
        'Si vuelves a jugar como invitado, empezarás una aventura nueva.',
      _ =>
        'Tu progreso se guarda en la sesión de este dispositivo. Si cierras la sesión o borras sus datos, no podrás recuperar tu perfil anónimo.',
    };
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 410),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset('assets/imagenes/goti.png', height: 148),
                    const SizedBox(height: 22),
                    Text(
                      titulo,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        color: AppColors.azulOscuro,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (sesion.ocupado)
                      const CircularProgressIndicator()
                    else ...[
                      Text(
                        aviso,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.texto,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 22),
                      FilledButton.icon(
                        onPressed: sesion.entrar,
                        icon: Icon(
                          sesion.haySesion ? Icons.refresh : Icons.play_arrow,
                        ),
                        label: Text(
                          sesion.haySesion
                              ? 'Validar sesión'
                              : 'Jugar como invitado',
                        ),
                      ),
                      if (sesion.haySesion)
                        TextButton(
                          onPressed: () => confirmarSalida(context, sesion),
                          child: const Text('Cerrar sesión'),
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
