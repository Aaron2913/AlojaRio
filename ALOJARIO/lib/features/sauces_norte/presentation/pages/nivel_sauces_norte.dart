import 'package:alojario/features/minijuegos/presentation/widgets/partida.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import '../../domain/entities/mision_sauces.dart';

import '../../domain/entities/avance_sauces.dart';

class NivelSaucesNortePage extends StatefulWidget {
  const NivelSaucesNortePage({super.key, required this.mision});
  final MisionSauces mision;
  @override
  State<NivelSaucesNortePage> createState() => _NivelSaucesNortePageState();
}

class _NivelSaucesNortePageState extends State<NivelSaucesNortePage>
    with PartidaConAvance<NivelSaucesNortePage> {
  bool _error = false;
  late final AvanceSauces _avance;
  int get _indice => _avance.indice;
  int? _elegida;
  bool _guardando = false;
  bool _terminado = false;
  bool get _explorando => _avance.explorando;
  Set<int> get _hallazgos => _avance.hallazgos;
  bool get _exploracionLista => _avance.exploracionLista;
  int get _metaHallazgos => _avance.meta;
  double _lluvia = .25;
  String _mensaje = 'Observa y elige una acción.';
  DesafioSauces get _d => widget.mision.preguntas[_indice];

  @override
  void initState() {
    super.initState();
    _avance = AvanceSauces(
      widget.mision,
      AppDependencies.catalogo.metaSauces(widget.mision.nivel),
    );
    iniciarAvance(JuegoNivel.sauces, widget.mision.nivel, _avance.restaurar);
  }

  void _guardarPaso() => guardarPaso(_avance.progreso);

  void _descubrir(int indice) {
    setState(() {
      if (!_avance.descubrir(indice)) {
        _mensaje = 'Tarea pendiente de revisar.';
        return;
      }
      _mensaje = switch (widget.mision.nivel) {
        1 =>
          '¡Hallazgo registrado! Los niños observan; los adultos capacitados mantienen la infraestructura.',
        2 =>
          'Observa el recorrido: el agua baja y puede acumularse sin que el río se haya desbordado.',
        _ => '¡Tarea añadida al tablero de preparación comunitaria!',
      };
    });
    _guardarPaso();
  }

  Widget _actividadExploracion() {
    if (widget.mision.nivel == 1) {
      final objetos = AppDependencies.catalogo.estacion1;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (var i = 0; i < objetos.length; i++)
            AnimatedScale(
              scale: _hallazgos.contains(i) ? 1.08 : 1,
              duration: const Duration(milliseconds: 220),
              child: ActionChip(
                key: Key('hallazgo_$i'),
                avatar: Icon(objetos[i].$1),
                label: Text(
                  '${_hallazgos.contains(i) ? '✓ ' : ''}${objetos[i].$2}',
                ),
                onPressed: () => _descubrir(i),
              ),
            ),
        ],
      );
    }
    if (widget.mision.nivel == 2) {
      final puntos = AppDependencies.catalogo.estacion2;
      return Column(
        children: [
          const Text(
            'SIMULACIÓN EDUCATIVA · Intensidad de lluvia',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color: AppColors.texto,
            ),
          ),
          Slider(value: _lluvia, onChanged: (v) => setState(() => _lluvia = v)),
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            height: 32 + 55 * _lluvia,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.azulRio.withValues(alpha: .25 + .35 * _lluvia),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.water_rounded, color: AppColors.azulOscuro),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < puntos.length; i++)
            ListTile(
              key: Key('hallazgo_$i'),
              onTap: () => _descubrir(i),
              leading: Icon(
                _hallazgos.contains(i)
                    ? Icons.check_circle
                    : Icons.touch_app_outlined,
              ),
              title: Text(puntos[i]),
            ),
        ],
      );
    }
    final tareas = AppDependencies.catalogo.estacion5;
    return Column(
      children: [
        const Text(
          'TABLERO DE PREPARACIÓN',
          style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.texto),
        ),
        for (var i = 0; i < tareas.length; i++)
          CheckboxListTile(
            key: Key('hallazgo_$i'),
            value: _hallazgos.contains(i),
            onChanged: (_) => _descubrir(i),
            title: Text(tareas[i]),
          ),
      ],
    );
  }

  void _responder(int i) {
    if (_elegida != null || _guardando) return;
    setState(() {
      _elegida = i;
      _mensaje = i == _d.correcta
          ? '¡Excelente! ${_d.explicacion}'
          : 'Buen intento. ${_d.explicacion}';
    });
    if (i != _d.correcta) {
      Future<void>.delayed(const Duration(milliseconds: 850), () {
        if (mounted) setState(() => _elegida = null);
      });
    }
  }

  Future<void> _continuar() async {
    if (_elegida != _d.correcta || _guardando) return;
    if (_avance.avanzar(_elegida)) {
      setState(() {
        _elegida = null;
        _mensaje = '¡Siguiente desafío!';
      });
      _guardarPaso();
      return;
    }
    setState(() => _guardando = true);
    try {
      final resultado = await AppDependencies.jugadorController.completarNivel(
        JuegoNivel.sauces,
        widget.mision.nivel,
      );
      if (mounted) {
        setState(() {
          _terminado = true;
          _mensaje = resultado.mensajePremio;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = true;
          _mensaje = 'No se pudo confirmar. Reintenta el guardado.';
        });
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_terminado) {
      return AlojarioPage(
        barraInferior: false,
        titulo: '¡Estación completada!',
        subtitulo: widget.mision.titulo,
        pestanaActiva: 1,
        children: [
          MascotaGuia(
            mensaje:
                '¡Tu comunidad cuenta con un guardián preparado! $_mensaje',
          ),
          const SizedBox(height: 18),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            builder: (_, v, _) => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (_) => Transform.scale(
                  scale: v,
                  child: const Icon(
                    Icons.star_rounded,
                    size: 52,
                    color: AppColors.recompensa,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (widget.mision.nivel == ProgressionNiveles.maximo)
            const AlojarioCard(
              color: AppColors.naturaleza,
              child: Text(
                'MEDALLA DESBLOQUEADA · GUARDIÁN DE SAUCES NORTE',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
            ),
          const SizedBox(height: 12),
          AccionesNivel(
            juego: JuegoNivel.sauces,
            nivel: widget.mision.nivel,
            volver: 'VOLVER A ESTACIONES',
            crear: (n) => NivelSaucesNortePage(
              mision: AppDependencies.catalogo.sauces[n - 1],
            ),
          ),
        ],
      );
    }
    return partida(
      iniciada: _hallazgos.isNotEmpty || _indice > 0 || _elegida != null,
      guardando: _guardando,
      titulo: widget.mision.titulo,
      subtitulo: widget.mision.descripcion,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(
            end: _explorando
                ? _hallazgos.length / (_metaHallazgos * 4)
                : (_indice +
                          (_elegida == _d.correcta ? 1 : 0) +
                          (_exploracionLista ? 1 : 0)) /
                      (widget.mision.preguntas.length +
                          (_exploracionLista ? 1 : 0)),
          ),
          duration: const Duration(milliseconds: 400),
          builder: (_, v, _) => LinearProgressIndicator(
            value: v,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 14),
        MascotaGuia(compacta: true, mensaje: _mensaje),
        const SizedBox(height: 15),
        if (_explorando) ...[
          AlojarioCard(color: AppColors.crema, child: _actividadExploracion()),
          const SizedBox(height: 14),
          BotonAlojario(
            texto: _exploracionLista
                ? 'CONTINUAR LA MISIÓN'
                : 'DESCUBRE $_metaHallazgos ELEMENTOS (${_hallazgos.length}/$_metaHallazgos)',
            onPressed: _exploracionLista
                ? () => setState(() {
                    _avance.iniciarPreguntas();
                    _guardarPaso();
                    _mensaje =
                        '¡Exploración completa! Ahora aplica lo aprendido.';
                  })
                : null,
          ),
        ] else ...[
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: AlojarioCard(
              key: ValueKey(_indice),
              color: AppColors.crema,
              child: Text(
                _d.situacion,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
            ),
          ),
          const SizedBox(height: 13),
          for (var i = 0; i < _d.opciones.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: _elegida == i
                    ? (i == _d.correcta
                          ? AppColors.naturaleza
                          : const Color(0xFFFFD8CC))
                    : Colors.white,
                borderRadius: BorderRadius.circular(20),
                child: ListTile(
                  key: Key('opcion_$i'),
                  onTap: () => _responder(i),
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text(
                    _d.opciones[i],
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          if (_elegida == _d.correcta)
            BotonAlojario(
              texto: _guardando
                  ? 'GUARDANDO…'
                  : _error
                  ? 'REINTENTAR GUARDADO'
                  : _indice == widget.mision.preguntas.length - 1
                  ? 'COMPLETAR ESTACIÓN'
                  : 'SIGUIENTE DESAFÍO',
              onPressed: _guardando ? null : _continuar,
            ),
          if (_guardando)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: LinearProgressIndicator(),
            ),
        ],
      ],
    );
  }
}
