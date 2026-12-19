import 'package:alojario/features/minijuegos/presentation/widgets/partida.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import 'package:alojario/core/widgets/personaje_estilo.dart';
import '../../data/datasources/misiones_sauces_local_datasource.dart';
import '../../domain/entities/mision_sauces.dart';

class GuardianesSaucesNortePage extends StatefulWidget {
  const GuardianesSaucesNortePage({super.key});
  @override
  State<GuardianesSaucesNortePage> createState() =>
      _GuardianesSaucesNortePageState();
}

class _GuardianesSaucesNortePageState extends State<GuardianesSaucesNortePage> {
  bool _abriendo = false;
  bool _disponible(int n) =>
      AppDependencies.jugadorController.desbloqueado(JuegoNivel.sauces, n);
  Future<void> _abrir(MisionSauces m) async {
    if (_abriendo || !_disponible(m.nivel)) return;
    setState(() => _abriendo = true);
    await abrirPagina<void>(context, NivelSaucesNortePage(mision: m));
    if (mounted) setState(() => _abriendo = false);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppDependencies.jugadorController,
    builder: (_, _) => AlojarioPage(
      titulo: 'Guardianes de Sauces Norte',
      subtitulo:
          'El desafío de la lluvia · ilustración educativa, no mapa oficial de riesgo',
      pestanaActiva: 1,
      children: [
        const _Escenario(),
        const SizedBox(height: 14),
        const AlojarioCard(
          color: AppColors.crema,
          child: Text(
            'Basado en diez entrevistas anónimas: moradores reportaron agua y residuos que bajan desde calles altas, acumulación cerca de la parada, dificultades para caminar y afectaciones al transporte y al comercio. Son testimonios comunitarios, no una verificación técnica ni una atribución automática a El Niño.',
            style: TextStyle(color: AppColors.texto, height: 1.35),
          ),
        ),
        const SizedBox(height: 14),
        const MascotaGuia(
          compacta: true,
          mensaje: 'Recorre cinco estaciones y aprende a actuar con seguridad.',
        ),
        const SizedBox(height: 16),
        for (final m in MisionesSaucesLocalDataSource.niveles)
          _Estacion(
            mision: m,
            disponible: _disponible(m.nivel),
            completada: AppDependencies.jugadorController.completo(
              m.actividadId,
            ),
            onTap: () => _abrir(m),
          ),
      ],
    ),
  );
}

class _Escenario extends StatelessWidget {
  const _Escenario();
  @override
  Widget build(BuildContext context) {
    final mascota =
        AppDependencies.jugadorController.jugador?.personaje ?? 'Goti';
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: .88, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Transform.scale(scale: v, child: child),
      child: Container(
        height: 210,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFCDEEFF), Color(0xFFE4F5D8)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          children: [
            const Positioned(
              top: 20,
              left: 25,
              child: Icon(Icons.cloud, size: 55, color: Colors.white),
            ),
            const Positioned(
              top: 58,
              left: 45,
              child: Icon(Icons.water_drop, color: AppColors.azulRio),
            ),
            const Positioned(
              bottom: 30,
              left: 20,
              child: Icon(
                Icons.house_rounded,
                size: 62,
                color: AppColors.recompensa,
              ),
            ),
            const Positioned(
              bottom: 25,
              left: 110,
              child: Icon(
                Icons.directions_bus_rounded,
                size: 46,
                color: AppColors.azulOscuro,
              ),
            ),
            const Positioned(
              bottom: 18,
              right: 12,
              child: Icon(
                Icons.water_rounded,
                size: 88,
                color: AppColors.azulRio,
              ),
            ),
            Positioned(
              right: 92,
              bottom: 18,
              child: PersonajeEstilo(personaje: mascota, ancho: 72, alto: 90),
            ),
            const Positioned(
              left: 10,
              right: 10,
              bottom: 5,
              child: Text(
                'Escenario ilustrativo de calles altas y bajas',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, color: AppColors.texto),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Estacion extends StatelessWidget {
  const _Estacion({
    required this.mision,
    required this.disponible,
    required this.completada,
    required this.onTap,
  });
  final MisionSauces mision;
  final bool disponible, completada;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AnimatedOpacity(
      opacity: disponible ? 1 : .52,
      duration: const Duration(milliseconds: 250),
      child: AlojarioCard(
        onTap: disponible ? onTap : null,
        child: Row(
          children: [
            CircleAvatar(
              radius: 27,
              backgroundColor: completada
                  ? AppColors.naturaleza
                  : AppColors.fondo,
              child: Icon(
                completada
                    ? Icons.check
                    : disponible
                    ? Icons.location_on
                    : Icons.lock,
                color: AppColors.texto,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ESTACIÓN ${mision.nivel} · ${mision.titulo}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                  Text(
                    completada
                        ? 'COMPLETADO · Practicar'
                        : disponible
                        ? 'DISPONIBLE · +${JuegoNivel.sauces.premio(mision.nivel)} 💧'
                        : 'BLOQUEADO',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      color: AppColors.azulOscuro,
                    ),
                  ),
                ],
              ),
            ),
            if (disponible) const Icon(Icons.chevron_right),
          ],
        ),
      ),
    ),
  );
}

class NivelSaucesNortePage extends StatefulWidget {
  const NivelSaucesNortePage({super.key, required this.mision});
  final MisionSauces mision;
  @override
  State<NivelSaucesNortePage> createState() => _NivelSaucesNortePageState();
}

class _NivelSaucesNortePageState extends State<NivelSaucesNortePage>
    with PartidaConAvance<NivelSaucesNortePage> {
  bool _error = false;
  int _indice = 0;
  int? _elegida;
  bool _guardando = false;
  bool _terminado = false;
  late bool _explorando;
  final Set<int> _hallazgos = {};
  double _lluvia = .25;
  String _mensaje = 'Observa y elige una acción.';
  DesafioSauces get _d => widget.mision.preguntas[_indice];

  @override
  void initState() {
    super.initState();
    _explorando = const {1, 2, 5}.contains(widget.mision.nivel);
    iniciarAvance(JuegoNivel.sauces, widget.mision.nivel, (estado) {
      final lista = estado['hallazgos'];
      if (lista is List) {
        _hallazgos.addAll(
          lista.whereType<int>().where((i) => i >= 0 && i < _metaHallazgos),
        );
      }
      if (_exploracionLista && estado['explorando'] == false) {
        _explorando = false;
      }
      final i = estado['indice'];
      if (!_explorando &&
          i is int &&
          i >= 0 &&
          i < widget.mision.preguntas.length) {
        _indice = i;
      }
    });
  }

  int get _metaHallazgos => widget.mision.nivel == 1 ? 6 : 3;
  bool get _exploracionLista => _hallazgos.length >= _metaHallazgos;

  void _guardarPaso() => guardarPaso({
    'indice': _indice,
    'explorando': _explorando,
    'hallazgos': _hallazgos.toList(),
  });

  void _descubrir(int indice) {
    setState(() {
      if (widget.mision.nivel == 5 && _hallazgos.contains(indice)) {
        _hallazgos.remove(indice);
        _mensaje = 'Tarea pendiente de revisar.';
        return;
      }
      _hallazgos.add(indice);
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
      const objetos = [
        (Icons.local_drink_outlined, 'Botella'),
        (Icons.shopping_bag_outlined, 'Funda'),
        (Icons.park_outlined, 'Árbol'),
        (Icons.delete_outline, 'Contenedor'),
        (Icons.water_outlined, 'Desagüe'),
        (Icons.grass_outlined, 'Área verde'),
      ];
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
      const puntos = ['Calle alta', 'Desagüe', 'Parte baja'];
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
    const tareas = [
      'Separar residuos',
      'Reconocer una parte baja sin acercarse al agua',
      'Preparar avisos e indicaciones oficiales',
    ];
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
    if (_indice < widget.mision.preguntas.length - 1) {
      setState(() {
        _indice++;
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
          if (widget.mision.nivel == 5)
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
              mision: MisionesSaucesLocalDataSource.niveles[n - 1],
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
                    _explorando = false;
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
