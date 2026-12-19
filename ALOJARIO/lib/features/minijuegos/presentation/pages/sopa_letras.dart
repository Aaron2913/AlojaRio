import 'package:alojario/features/minijuegos/presentation/widgets/partida.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import '../../data/datasources/sopa_letras_local_datasource.dart';
import '../../domain/entities/palabra_oculta.dart';
import '../../domain/usecases/validar_trayecto_letras.dart';
import '../../domain/usecases/reglas_desbloqueo_nivel.dart';

class SopaLetrasNivelesPage extends StatefulWidget {
  const SopaLetrasNivelesPage({super.key});

  @override
  State<SopaLetrasNivelesPage> createState() => _SopaLetrasNivelesPageState();
}

class _SopaLetrasNivelesPageState extends State<SopaLetrasNivelesPage> {
  bool _abriendo = false;

  Future<void> _abrir(NivelSopaLetras nivel) async {
    if (_abriendo) return;
    setState(() => _abriendo = true);
    await abrirPagina<void>(context, SopaLetrasPage(nivel: nivel.numero));
    if (mounted) setState(() => _abriendo = false);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppDependencies.jugadorController,
    builder: (context, _) => AlojarioPage(
      titulo: 'Sopa de letras',
      subtitulo: 'Sigue el camino de palabras junto a tu compañero.',
      colorFondo: AppColors.crema,
      pestanaActiva: 2,
      children: [
        MascotaGuia(compacta: true, mensaje: _mensajeProgreso()),
        const SizedBox(height: 18),
        for (final nivel in SopaLetrasLocalDataSource.niveles)
          _TarjetaNivel(
            nivel: nivel,
            onAbrir: () => _abrir(nivel),
            bloqueadaPorApertura: _abriendo,
          ),
      ],
    ),
  );

  String _mensajeProgreso() {
    final control = AppDependencies.jugadorController;
    final completados = SopaLetrasLocalDataSource.niveles
        .where((nivel) => control.completo(nivel.actividadId))
        .length;
    if (completados == 0) return '¡Empecemos por el nivel 1!';
    if (completados == SopaLetrasLocalDataSource.niveles.length) {
      return '¡Excelente! Completaste todo el camino.';
    }
    return '¡Excelente! Ya superaste $completados. ¡Vamos por el siguiente desafío!';
  }
}

class _TarjetaNivel extends StatelessWidget {
  static const _reglas = ReglasDesbloqueoNivel();
  const _TarjetaNivel({
    required this.nivel,
    required this.onAbrir,
    required this.bloqueadaPorApertura,
  });
  final NivelSopaLetras nivel;
  final VoidCallback onAbrir;
  final bool bloqueadaPorApertura;

  @override
  Widget build(BuildContext context) {
    final controller = AppDependencies.jugadorController;
    final desbloqueado = _reglas.estaDesbloqueado(
      nivel: nivel.numero,
      prefijoActividad: JuegoNivel.sopa.prefijo,
      estaCompletada: controller.completo,
    );
    final completo = controller.completo(nivel.actividadId);
    final disponible = desbloqueado && !completo;
    final premio = controller.premioDisponible(JuegoNivel.sopa, nivel.numero);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: .94, end: 1),
      duration: Duration(milliseconds: 250 + nivel.numero * 60),
      curve: Curves.easeOutBack,
      builder: (_, escala, child) =>
          Transform.scale(scale: escala, child: child),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: AlojarioCard(
          color: desbloqueado ? Colors.white : const Color(0xFFE8E8E8),
          onTap: !desbloqueado || bloqueadaPorApertura ? null : onAbrir,
          child: Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: completo
                    ? AppColors.naturaleza
                    : AppColors.fondo,
                child: Icon(
                  completo
                      ? Icons.check_rounded
                      : desbloqueado
                      ? Icons.grid_view_rounded
                      : Icons.lock_outline,
                  color: AppColors.texto,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NIVEL ${nivel.numero} · ${nivel.tamano}×${nivel.tamano}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.texto,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nivel.descripcion,
                      style: const TextStyle(color: AppColors.azulOscuro),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      completo
                          ? '✓ COMPLETADO · Practicar'
                          : disponible
                          ? premio > 0
                                ? 'DISPONIBLE · +$premio 💧'
                                : 'DISPONIBLE · PREMIO COBRADO'
                          : '🔒 Completa el nivel anterior',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.azulOscuro,
                      ),
                    ),
                  ],
                ),
              ),
              if (desbloqueado) const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class SopaLetrasPage extends StatefulWidget {
  const SopaLetrasPage({super.key, this.nivel = 1});
  final int nivel;
  @override
  State<SopaLetrasPage> createState() => _SopaLetrasPageState();
}

class _SopaLetrasPageState extends State<SopaLetrasPage> {
  static const _validarTrayecto = ValidarTrayectoLetras();
  static const _validarPalabra = ValidarPalabraSopa();
  static const _colores = <Color>[
    Color(0xFF8BD9F7),
    Color(0xFFFFE187),
    Color(0xFFB9EEC9),
    Color(0xFFDCC5FF),
    Color(0xFFFFC7AE),
    Color(0xFFA9E6DF),
  ];
  late final NivelSopaLetras nivel;
  final List<int> _seleccion = [];
  final Map<String, List<int>> _encontradas = {};
  bool _cargando = true;
  bool _guardando = false;
  bool _confirmado = false;
  bool _practica = false;
  bool _falloCarga = false;
  bool _pendiente = false;
  bool _error = false;
  bool _arrastrando = false;
  String _mensaje = 'Toca letras seguidas o desliza sobre ellas';
  Timer? _timerError;

  int get _n => nivel.tamano;
  bool get _terminado => _encontradas.length == nivel.objetivos.length;
  String get _textoSeleccionado =>
      _seleccion.map((i) => nivel.filas[i ~/ _n][i % _n]).join();
  @override
  void initState() {
    super.initState();
    nivel = SopaLetrasLocalDataSource.porNumero(widget.nivel);
    _practica = AppDependencies.jugadorController.completo(nivel.actividadId);
    if (_practica ||
        !AppDependencies.jugadorController.desbloqueado(
          JuegoNivel.sopa,
          widget.nivel,
        )) {
      _cargando = false;
    } else {
      _cargar();
    }
  }

  @override
  void dispose() {
    _timerError?.cancel();
    super.dispose();
  }

  Future<void> _cargar() async {
    if (_falloCarga) {
      setState(() {
        _cargando = true;
        _falloCarga = false;
      });
    }
    try {
      final progreso = await AppDependencies.jugadorController
          .cargarProgresoJuego(nivel.actividadId);
      final palabras = progreso?['encontradas'];
      if (palabras is List) {
        for (final objetivo in nivel.objetivos) {
          if (palabras.contains(objetivo.texto)) {
            _encontradas[objetivo.texto] = objetivo.posiciones;
          }
        }
      }
      if (_terminado) {
        _mensaje = 'Tablero resuelto. Confirma el guardado para continuar.';
        return;
      }
      _mensaje = 'Toca letras seguidas o desliza sobre ellas';
    } catch (error) {
      _falloCarga = true;
      _mensaje = AppException.mensaje(
        error,
        'No pudimos recuperar tu partida. Inténtalo de nuevo.',
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _guardar() => _practica
      ? Future.value()
      : AppDependencies.jugadorController
            .guardarProgresoJuego(nivel.actividadId, {
              'nivel': nivel.numero,
              'encontradas': _encontradas.keys.toList(),
              'completado': _terminado,
            });

  void _iniciar(int posicion) {
    if (_cargando || _guardando || _terminado) return;
    setState(() {
      _error = false;
      _seleccion
        ..clear()
        ..add(posicion);
      _mensaje = 'Sigue en línea recta';
    });
  }

  void _agregar(int posicion) {
    if (_guardando || _cargando || _terminado) return;
    if (_seleccion.isEmpty) return _iniciar(posicion);
    if (_seleccion.length > 1 &&
        posicion == _seleccion[_seleccion.length - 2]) {
      setState(() => _seleccion.removeLast());
      return;
    }
    if (!_validarTrayecto(_seleccion, posicion, columnas: _n)) return;
    HapticFeedback.selectionClick();
    setState(() => _seleccion.add(posicion));
  }

  int? _indiceEn(Offset posicion, double lado) {
    if (posicion.dx < 0 ||
        posicion.dy < 0 ||
        posicion.dx >= lado ||
        posicion.dy >= lado) {
      return null;
    }
    final celda = lado / _n;
    final columna = (posicion.dx / celda).floor();
    final fila = (posicion.dy / celda).floor();
    return fila * _n + columna;
  }

  Future<void> _verificar() async {
    if (_seleccion.isEmpty || _guardando || _cargando || _terminado) return;
    final encontrada = _validarPalabra(
      _seleccion,
      nivel.objetivos,
      _encontradas.keys.toSet(),
      filas: nivel.filas,
      columnas: _n,
    );
    if (encontrada == null) {
      HapticFeedback.lightImpact();
      _timerError?.cancel();
      setState(() {
        _error = true;
        _mensaje = '¡Buen intento! Sigue buscando';
      });
      _timerError = Timer(const Duration(milliseconds: 500), () {
        if (mounted) {
          setState(() {
            _error = false;
            _seleccion.clear();
          });
        }
      });
      return;
    }
    HapticFeedback.mediumImpact();
    setState(() {
      _encontradas[encontrada.texto] = List<int>.from(_seleccion);
      _seleccion.clear();
      _mensaje = '¡Encontraste ${encontrada.texto}!';
    });
    if (_terminado) {
      await _completarNivel();
      return;
    }
    await _guardarParcial();
  }

  Future<void> _guardarParcial() async {
    if (_guardando) return;
    setState(() => _guardando = true);
    try {
      await _guardar();
      if (mounted && _pendiente) {
        setState(() {
          _pendiente = false;
          _mensaje = '¡Progreso guardado!';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _pendiente = true;
          _mensaje = AppException.mensaje(
            error,
            'Tu palabra sigue aquí. Falta guardar la partida.',
          );
        });
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _completarNivel() async {
    if (_guardando) return;
    setState(() => _guardando = true);
    try {
      // La RPC comprueba el tablero persistido. También hay que reenviarlo al reintentar.
      await _guardar();
      final resultado = await AppDependencies.jugadorController.completarNivel(
        JuegoNivel.sopa,
        nivel.numero,
      );
      if (!mounted) return;
      setState(() {
        _confirmado = true;
        _mensaje = '¡Nivel superado! ${resultado.mensajePremio}';
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _mensaje = AppException.mensaje(
            error,
            'Nivel completo. Falta confirmar el guardado.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Color? _colorFijo(int posicion) {
    for (var i = 0; i < nivel.objetivos.length; i++) {
      if (_encontradas[nivel.objetivos[i].texto]?.contains(posicion) ?? false) {
        return _colores[i % _colores.length];
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final progreso = _encontradas.length / nivel.objetivos.length;
    final control = AppDependencies.jugadorController;
    if (!control.desbloqueado(JuegoNivel.sopa, widget.nivel)) {
      return const AlojarioPage(
        titulo: 'Sopa de letras',
        subtitulo: 'Completa primero el nivel anterior.',
        barraInferior: false,
        children: [],
      );
    }
    final premio = control.premioDisponible(JuegoNivel.sopa, widget.nivel);
    if (_falloCarga) {
      return AlojarioPage(
        titulo: 'Sopa de letras',
        subtitulo: nivel.descripcion,
        pestanaActiva: 2,
        children: [
          Text(_mensaje, textAlign: TextAlign.center),
          FilledButton.icon(
            onPressed: _cargar,
            icon: const Icon(Icons.refresh),
            label: const Text('Recuperar partida'),
          ),
        ],
      );
    }
    return SalidaPartida(
      confirmar:
          !_confirmado && (_seleccion.isNotEmpty || _encontradas.isNotEmpty),
      guardando: _guardando,
      pendiente: _pendiente || (_terminado && !_confirmado),
      practica: _practica,
      child: AlojarioPage(
        barraInferior: false,
        titulo: 'Sopa · Nivel ${nivel.numero}',
        subtitulo:
            '${nivel.descripcion} · ${ProgressionNiveles.dificultad(nivel.numero)} · ${_confirmado
                ? 'Completado'
                : premio > 0
                ? '+$premio 💧'
                : 'Práctica'}',
        colorFondo: AppColors.crema,
        pestanaActiva: 2,
        children: [
          if (_cargando || _guardando) const LinearProgressIndicator(),
          if (_pendiente && !_terminado)
            TextButton.icon(
              onPressed: _guardando ? null : _guardarParcial,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar guardado'),
            ),
          AlojarioCard(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'PROGRESO',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    Text(
                      '${_encontradas.length} / ${nivel.objetivos.length}',
                      style: const TextStyle(
                        color: AppColors.azulOscuro,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: progreso),
                  duration: const Duration(milliseconds: 400),
                  builder: (_, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                    backgroundColor: AppColors.fondo,
                    color: AppColors.naturaleza,
                  ),
                ),
                const SizedBox(height: 8),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Text(
                    _textoSeleccionado.isEmpty
                        ? 'Elige una letra'
                        : _textoSeleccionado,
                    key: const Key('sopa_seleccion_texto'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final lado = constraints.maxWidth;
                    return Listener(
                      key: const Key('sopa_tablero'),
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (event) {
                        _arrastrando = false;
                        final i = _indiceEn(event.localPosition, lado);
                        if (i == null) return;
                        if (_seleccion.isEmpty || _error) {
                          _iniciar(i);
                        } else {
                          _agregar(i);
                        }
                      },
                      onPointerMove: (event) {
                        final i = _indiceEn(event.localPosition, lado);
                        if (i != null &&
                            (_seleccion.isEmpty || i != _seleccion.last)) {
                          _arrastrando = true;
                          _agregar(i);
                        }
                      },
                      onPointerUp: (_) {
                        if (_arrastrando) _verificar();
                        _arrastrando = false;
                      },
                      onPointerCancel: (_) {
                        _arrastrando = false;
                        setState(() => _seleccion.clear());
                      },
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (_) {},
                        child: IgnorePointer(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: CustomPaint(
                              painter: _TrazoSopa(
                                List<int>.of(_seleccion),
                                _n,
                                _error ? Colors.red : AppColors.azulRio,
                              ),
                              child: GridView.builder(
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: _n * _n,
                                gridDelegate:
                                    SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: _n,
                                      mainAxisSpacing: 3,
                                      crossAxisSpacing: 3,
                                    ),
                                itemBuilder: (_, i) => _casilla(i),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < nivel.objetivos.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _encontradas.containsKey(nivel.objetivos[i].texto)
                        ? _colores[i % _colores.length]
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${_encontradas.containsKey(nivel.objetivos[i].texto) ? '✓ ' : ''}'
                    '${nivel.objetivos[i].texto}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Text(
              _mensaje,
              key: ValueKey(_mensaje),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: _error ? Colors.red.shade700 : AppColors.azulOscuro,
              ),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Text(
              _textoSeleccionado.isEmpty
                  ? 'Elige una letra'
                  : _textoSeleccionado,
              key: ValueKey(_textoSeleccionado),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: AppColors.texto,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.center,
            children: [
              TextButton.icon(
                onPressed: _seleccion.isEmpty
                    ? null
                    : () => setState(() {
                        _seleccion.removeLast();
                      }),
                icon: const Icon(Icons.undo),
                label: const Text('DESHACER'),
              ),
              TextButton.icon(
                onPressed: _seleccion.isEmpty
                    ? null
                    : () => setState(() {
                        _seleccion.clear();
                      }),
                icon: const Icon(Icons.close),
                label: const Text('CANCELAR'),
              ),
              if (!_arrastrando)
                FilledButton(
                  onPressed: _seleccion.isEmpty ? null : _verificar,
                  child: const Text('COMPROBAR'),
                ),
            ],
          ),
          if (_terminado) ...[
            const SizedBox(height: 16),
            _VictoriaNivel(
              nivel: nivel.numero,
              guardando: _guardando,
              confirmado: _confirmado,
              reintentar: _guardando || _confirmado ? null : _completarNivel,
              volverANiveles: _guardando
                  ? null
                  : () => Navigator.of(context).maybePop(),
              siguiente: _confirmado && nivel.numero < 5
                  ? () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (_) => SopaLetrasPage(nivel: nivel.numero + 1),
                      ),
                    )
                  : null,
            ),
          ],
        ],
      ),
    );
  }

  Widget _casilla(int index) {
    final fija = _colorFijo(index);
    final seleccionada = _seleccion.contains(index);
    final color =
        fija ??
        (_error && seleccionada
            ? const Color(0xFFFFCDD2)
            : seleccionada
            ? const Color(0xFFBDEBFA)
            : Colors.white);
    return Semantics(
      button: true,
      label:
          'Fila ${index ~/ _n + 1}, columna ${index % _n + 1}, '
          'letra ${nivel.filas[index ~/ _n][index % _n]}',
      child: Semantics(
        key: Key('sopa_casilla_$index'),
        child: AnimatedScale(
          scale: seleccionada ? 1.06 : 1,
          duration: const Duration(milliseconds: 130),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(_n > 9 ? 5 : 9),
              border: Border.all(
                color: _error && seleccionada
                    ? Colors.red
                    : const Color(0xFF9CCFE2),
                width: seleccionada ? 2 : 1,
              ),
            ),
            child: Text(
              nivel.filas[index ~/ _n][index % _n],
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: AppColors.texto,
                fontSize: _n > 10
                    ? 12
                    : _n > 8
                    ? 15
                    : 19,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VictoriaNivel extends StatelessWidget {
  const _VictoriaNivel({
    required this.nivel,
    required this.guardando,
    required this.confirmado,
    required this.reintentar,
    required this.volverANiveles,
    this.siguiente,
  });
  final int nivel;
  final bool guardando;
  final bool confirmado;
  final VoidCallback? reintentar;
  final VoidCallback? volverANiveles;
  final VoidCallback? siguiente;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: .75, end: 1),
    duration: const Duration(milliseconds: 500),
    curve: Curves.elasticOut,
    builder: (_, value, child) => Transform.scale(scale: value, child: child),
    child: AlojarioCard(
      color: AppColors.recompensa,
      child: Column(
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            size: 52,
            color: AppColors.texto,
          ),
          Text(
            '¡NIVEL $nivel SUPERADO!',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: AppColors.texto,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            guardando
                ? 'Guardando tu avance…'
                : confirmado
                ? 'Avance confirmado en tu perfil'
                : 'Falta confirmar el avance. Revisa tu conexión.',
          ),
          if (reintentar != null) ...[
            const SizedBox(height: 12),
            BotonAlojario(
              texto: 'REINTENTAR GUARDADO',
              icono: Icons.sync_rounded,
              onPressed: reintentar,
            ),
          ],
          if (confirmado)
            TextButton.icon(
              onPressed: () =>
                  Navigator.of(context).pushReplacement<void, void>(
                    MaterialPageRoute(
                      builder: (_) => SopaLetrasPage(nivel: nivel),
                    ),
                  ),
              icon: const Icon(Icons.replay),
              label: const Text('Volver a jugar'),
            ),
          if (siguiente != null) ...[
            const SizedBox(height: 12),
            BotonAlojario(
              texto: 'SIGUIENTE NIVEL',
              onPressed: guardando ? null : siguiente,
            ),
          ],
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: volverANiveles,
            icon: const Icon(Icons.map_rounded),
            label: const Text('VOLVER A NIVELES'),
          ),
        ],
      ),
    ),
  );
}

class _TrazoSopa extends CustomPainter {
  const _TrazoSopa(this.indices, this.columnas, this.color);
  final List<int> indices;
  final int columnas;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    if (indices.length < 2) return;
    final celda = size.width / columnas;
    final path = Path();
    for (var i = 0; i < indices.length; i++) {
      final punto = Offset(
        (indices[i] % columnas + .5) * celda,
        (indices[i] ~/ columnas + .5) * celda,
      );
      if (i == 0) {
        path.moveTo(punto.dx, punto.dy);
      } else {
        path.lineTo(punto.dx, punto.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: .45)
        ..strokeWidth = celda * .42
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _TrazoSopa oldDelegate) =>
      oldDelegate.indices != indices || oldDelegate.color != color;
}
