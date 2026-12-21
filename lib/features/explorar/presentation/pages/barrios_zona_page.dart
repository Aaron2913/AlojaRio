import 'package:alojario/core/navigation/navegacion.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/widgets/estado_contenido.dart';
import 'package:alojario/features/inicio/presentation/widgets/barra_navegacion.dart';
import '../../domain/entities/barrio.dart';
import '../../domain/usecases/buscar_barrios.dart';
import '../widgets/filtros_barrios.dart';
import '../widgets/foto_barrio.dart';
import 'historia_barrio_page.dart';

/// El mapa abre esta lista con una zona preseleccionada o con todo el catálogo.
class BarriosZonaPage extends StatefulWidget {
  const BarriosZonaPage({super.key, this.zonaId});
  final int? zonaId;

  @override
  State<BarriosZonaPage> createState() => _BarriosZonaPageState();
}

class _BarriosZonaPageState extends State<BarriosZonaPage> {
  final _texto = TextEditingController();
  bool _actualizando = false;
  Object? _error;
  Future<void> _actualizar() async {
    final control = AppDependencies.jugadorController;
    if (_actualizando || control.ocupado || !rutaActiva(context)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _actualizando = true;
      _error = null;
    });
    try {
      await control.recargar();
    } catch (error) {
      if (mounted) _error = error;
    } finally {
      if (mounted) setState(() => _actualizando = false);
    }
  }

  late FiltrosBarrios _filtros = FiltrosBarrios(zona: widget.zonaId);

  @override
  void dispose() {
    _texto.dispose();
    super.dispose();
  }

  void _limpiar() {
    FocusScope.of(context).unfocus();
    _texto.clear();
    setState(() => _filtros = const FiltrosBarrios());
  }

  Future<void> _elegir(BuscarBarrios busqueda) async {
    if (!rutaActiva(context)) return;
    FocusScope.of(context).unfocus();
    final nuevos = await showModalBottomSheet<FiltrosBarrios>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PanelFiltrosBarrios(
        busqueda: busqueda,
        inicial: _filtros,
        texto: _texto.text,
      ),
    );
    if (mounted && nuevos != null) setState(() => _filtros = nuevos);
  }

  @override
  Widget build(BuildContext context) {
    final control = AppDependencies.jugadorController;
    return Scaffold(
      backgroundColor: AppColors.fondo,
      bottomNavigationBar: barraNavegacionRaiz(context, seleccionado: 1),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListenableBuilder(
              listenable: control,
              builder: (context, _) {
                return _resultados(
                  context,
                  BuscarBarrios(control.catalogo.barrios, control.jugador),
                  _actualizando || control.ocupado,
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultados(
    BuildContext context,
    BuscarBarrios busqueda,
    bool ocupado,
  ) {
    final encontrados = busqueda.buscar(_texto.text, _filtros);
    final zona = _filtros.zona;
    final color = switch (zona) {
      1 => AppColors.naturaleza,
      2 => AppColors.recompensa,
      3 => AppColors.juegos,
      _ => AppColors.azulRio,
    };
    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(17, 8, 17, 28),
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Volver',
              onPressed: () => Navigator.maybePop(context),
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: AppColors.azulOscuro,
              ),
            ),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  zona == null
                      ? 'Explora los barrios'
                      : BuscarBarrios.zona(zona),
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    color: AppColors.texto,
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: 'Actualizar catálogo',
              onPressed: ocupado ? null : _actualizar,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        if (_actualizando)
          const LinearProgressIndicator(
            semanticsLabel: 'Actualizando catálogo',
          ),
        if (_error != null)
          EstadoContenido.fallo(
            _error,
            'No se pudo actualizar el catálogo. Vuelve a intentarlo.',
          ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .20),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('buscar_barrio'),
                controller: _texto,
                textInputAction: TextInputAction.search,
                autocorrect: false,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Barrio, zona o río',
                  fillColor: Colors.white,
                  filled: true,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _texto.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Borrar búsqueda',
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(_texto.clear),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 6,
                children: [
                  OutlinedButton.icon(
                    key: const Key('filtros_barrios'),
                    onPressed: () => _elegir(busqueda),
                    icon: const Icon(Icons.tune),
                    label: const Text('Filtros'),
                  ),
                  if (_filtros.activos || _texto.text.isNotEmpty)
                    TextButton(
                      onPressed: _limpiar,
                      child: const Text('Limpiar todo'),
                    ),
                ],
              ),
              if (_filtros.activos)
                Text(
                  [
                    if (zona != null) BuscarBarrios.zona(zona),
                    if (_filtros.rio != null) _filtros.rio!,
                    if (_filtros.juego != null)
                      BuscarBarrios.juego(_filtros.juego!),
                    if (_filtros.avance != null) _filtros.avance!.etiqueta,
                  ].join(' · '),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (encontrados.isEmpty)
          EstadoContenido(
            EstadoVista.vacio,
            busqueda.barrios.isEmpty
                ? 'Aún no hay barrios publicados.'
                : zona != null && !busqueda.zonas.contains(zona)
                ? 'Aún no hay barrios publicados en esta zona.'
                : 'No encontramos barrios. Prueba otra palabra o limpia los filtros.',
          )
        else ...[
          Semantics(
            liveRegion: true,
            child: Text(
              encontrados.length == 1
                  ? '1 barrio'
                  : '${encontrados.length} barrios',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 12),
          for (final barrio in encontrados)
            _TarjetaBarrio(
              key: ValueKey(barrio.id),
              barrio: barrio,
              avance: busqueda.avance(barrio),
              color: color,
            ),
          const Text(
            'Fotografías y mapas del periódico urbanístico de Loja (2026).',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.azulOscuro),
          ),
        ],
      ],
    );
  }
}

class _TarjetaBarrio extends StatelessWidget {
  const _TarjetaBarrio({
    super.key,
    required this.barrio,
    required this.avance,
    required this.color,
  });
  final Barrio barrio;
  final AvanceHistoria avance;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('barrio_${barrio.id}'),
        onTap: () {
          FocusScope.of(context).unfocus();
          abrirConZoom(
            context,
            HistoriaBarrioPage(barrioId: barrio.id),
            escala: .92,
            curva: Curves.easeOutBack,
            duracion: const Duration(milliseconds: 500),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Hero(
              tag: 'foto_${barrio.id}',
              child: FotoBarrio(barrio, height: 142),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          barrio.nombre,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: AppColors.texto,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          barrio.resumen,
                          style: const TextStyle(
                            color: AppColors.azulOscuro,
                            fontSize: 13,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${BuscarBarrios.zona(barrio.zonaId)} · ${barrio.rio}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.azulOscuro,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${BuscarBarrios.juego(barrio.juego)} · ${avance.etiqueta}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .35),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: AppColors.texto,
                      size: 20,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
