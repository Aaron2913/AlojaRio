import 'package:flutter/material.dart';
import 'barrios_zona_page.dart';

/// Compatibilidad con los enlaces de versiones anteriores: una zona ahora
/// abre primero su lista de barrios, en vez de una historia genérica.
class HistoriaZonaPage extends StatelessWidget {
  const HistoriaZonaPage({super.key, required this.zonaId});
  final int zonaId;
  @override
  Widget build(BuildContext context) => BarriosZonaPage(zonaId: zonaId);
}
