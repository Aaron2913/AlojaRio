import 'package:flutter/material.dart';
import 'salida_protegida.dart';

/// El primer push cambia la ruta actual de inmediato. Ignorar pulsaciones
/// posteriores y operaciones que terminaron en una pantalla ya retirada.
bool rutaActiva(BuildContext context) =>
    context.mounted && ModalRoute.of(context)?.isCurrent == true;

Future<T?> abrirPagina<T>(BuildContext context, Widget pagina) async {
  if (!rutaActiva(context)) return null;
  return Navigator.of(
    context,
  ).push<T>(MaterialPageRoute(builder: (_) => pagina));
}

void reemplazarPagina(
  BuildContext context,
  Widget pagina, {
  bool fundido = false,
}) {
  if (!rutaActiva(context)) return;
  final Route<void> ruta = fundido
      ? PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 550),
          pageBuilder: (_, _, _) => pagina,
          transitionsBuilder: (_, animacion, _, child) =>
              FadeTransition(opacity: animacion, child: child),
        )
      : MaterialPageRoute<void>(builder: (_) => pagina);
  Navigator.of(context).pushReplacement<void, void>(ruta);
}

void establecerRaiz(BuildContext context, Widget pagina) {
  if (!rutaActiva(context)) return;
  Navigator.of(context).pushAndRemoveUntil<void>(
    MaterialPageRoute(builder: (_) => pagina),
    (_) => false,
  );
}

Future<void> abrirConZoom(
  BuildContext context,
  Widget pagina, {
  required double escala,
  required Curve curva,
  required Duration duracion,
  Duration? regreso,
}) async {
  if (!rutaActiva(context)) return;
  await Navigator.of(context).push<void>(
    PageRouteBuilder<void>(
      transitionDuration: duracion,
      reverseTransitionDuration: regreso ?? const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => pagina,
      transitionsBuilder: (_, animacion, _, child) => FadeTransition(
        opacity: animacion,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: escala,
            end: 1,
          ).animate(CurvedAnimation(parent: animacion, curve: curva)),
          child: child,
        ),
      ),
    ),
  );
}

/// Cada navegador conserva su propia raíz. Al cerrar la sesión se descarta
/// el navegador completo, incluida la asociación con la pestaña de Inicio.
abstract final class PestanasInicio {
  static final _destinos = Expando<ValueChanged<int>>();

  static void vincular(
    ModalRoute<dynamic> ruta,
    ValueChanged<int>? seleccionar,
  ) {
    _destinos[ruta] = seleccionar;
  }

  static Future<void> volver(BuildContext context, int indice) async {
    if (!await SalidaProtegida.permitirCambioDePestana(context) ||
        !context.mounted ||
        !rutaActiva(context)) {
      return;
    }
    ValueChanged<int>? seleccionar;
    Navigator.of(context).popUntil((ruta) {
      seleccionar = _destinos[ruta];
      return seleccionar != null || ruta.isFirst;
    });
    seleccionar?.call(indice);
  }
}
