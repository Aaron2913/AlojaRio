import 'package:flutter/material.dart';

/// Consulta la misma decisión al usar Atrás, la flecha o una pestaña.
class SalidaProtegida extends StatelessWidget {
  const SalidaProtegida({
    super.key,
    required this.child,
    this.guardando = false,
    this.aviso,
  });

  final Widget child;
  final bool guardando;
  final String? aviso;

  static Future<bool> confirmar(BuildContext context, String? aviso) async {
    if (ModalRoute.of(context)?.isCurrent != true) return false;
    if (aviso == null) return true;
    final descartar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('¿Descartar los cambios?'),
        content: Text(aviso),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Descartar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Seguir editando'),
          ),
        ],
      ),
    );
    return descartar == true &&
        context.mounted &&
        ModalRoute.of(context)?.isCurrent == true;
  }

  static Future<bool> permitirCambioDePestana(BuildContext context) async {
    final salida = context.findAncestorWidgetOfExactType<SalidaProtegida>();
    if (salida?.guardando == true) return false;
    return confirmar(context, salida?.aviso);
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !guardando && aviso == null,
    onPopInvokedWithResult: (salio, resultado) async {
      if (salio || guardando || aviso == null) return;
      if (await confirmar(context, aviso) && context.mounted) {
        Navigator.of(context).pop(resultado);
      }
    },
    child: child,
  );
}
