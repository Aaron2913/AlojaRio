import 'package:flutter/material.dart';
import '../../domain/usecases/buscar_barrios.dart';

/// Aplicar confirma la selección. Atrás o cerrar conserva la consulta anterior.
class PanelFiltrosBarrios extends StatefulWidget {
  const PanelFiltrosBarrios({
    super.key,
    required this.busqueda,
    required this.inicial,
    required this.texto,
  });
  final BuscarBarrios busqueda;
  final FiltrosBarrios inicial;
  final String texto;

  @override
  State<PanelFiltrosBarrios> createState() => _PanelFiltrosBarriosState();
}

class _PanelFiltrosBarriosState extends State<PanelFiltrosBarrios> {
  late int? _zona = widget.inicial.zona;
  late String? _rio = widget.inicial.rio;
  late String? _juego = widget.inicial.juego;
  late AvanceHistoria? _avance = widget.inicial.avance;

  Widget _grupo<T>(
    String titulo,
    List<T> opciones,
    T? actual,
    String Function(T) etiqueta,
    ValueChanged<T?> cambiar,
  ) {
    if (opciones.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final opcion in opciones)
                ChoiceChip(
                  label: Text(etiqueta(opcion)),
                  selected: actual == opcion,
                  onSelected: (activo) =>
                      setState(() => cambiar(activo ? opcion : null)),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtros = FiltrosBarrios(
      zona: _zona,
      rio: _rio,
      juego: _juego,
      avance: _avance,
    );
    final cantidad = widget.busqueda.buscar(widget.texto, filtros).length;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filtrar barrios',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar filtros',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _grupo(
                      'Zona',
                      widget.busqueda.zonas,
                      _zona,
                      BuscarBarrios.zona,
                      (v) => _zona = v,
                    ),
                    _grupo(
                      'Río',
                      widget.busqueda.rios,
                      _rio,
                      (v) => v,
                      (v) => _rio = v,
                    ),
                    _grupo(
                      'Juego',
                      widget.busqueda.juegos,
                      _juego,
                      BuscarBarrios.juego,
                      (v) => _juego = v,
                    ),
                    _grupo(
                      'Historia',
                      AvanceHistoria.values,
                      _avance,
                      (v) => v.etiqueta,
                      (v) => _avance = v,
                    ),
                    TextButton.icon(
                      onPressed: !filtros.activos
                          ? null
                          : () => setState(() {
                              _zona = null;
                              _rio = null;
                              _juego = null;
                              _avance = null;
                            }),
                      icon: const Icon(Icons.filter_alt_off_outlined),
                      label: const Text('Quitar filtros'),
                    ),
                  ],
                ),
              ),
            ),
            FilledButton(
              key: const Key('aplicar_filtros'),
              onPressed: () => Navigator.pop(context, filtros),
              child: Text(
                cantidad == 1 ? 'Ver 1 barrio' : 'Ver $cantidad barrios',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
