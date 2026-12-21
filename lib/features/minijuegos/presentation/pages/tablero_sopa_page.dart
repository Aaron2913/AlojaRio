import 'package:alojario/core/navigation/navegacion.dart';
import 'package:alojario/features/minijuegos/presentation/widgets/partida.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import '../../domain/entities/palabra_oculta.dart';

import '../state/sopa_controller.dart';
import '../widgets/victoria_sopa.dart';

class SopaLetrasPage extends StatefulWidget {
  const SopaLetrasPage({super.key, this.nivel = 1});
  final int nivel;
  @override
  State<SopaLetrasPage> createState() => _SopaLetrasPageState();
}

class _SopaLetrasPageState extends State<SopaLetrasPage> {
  static const _colores = <Color>[
    Color(0xFF8BD9F7),
    Color(0xFFFFE187),
    Color(0xFFB9EEC9),
    Color(0xFFDCC5FF),
    Color(0xFFFFC7AE),
    Color(0xFFA9E6DF),
  ];
  late final SopaController _partida;
  NivelSopaLetras get nivel => _partida.tablero.nivel;
  int get _n => nivel.tamano;
  bool _arrastrando = false;

  @override
  void initState() {
    super.initState();
    _partida = SopaController(AppDependencies.jugadorController, widget.nivel);
    _partida.cargar();
    _partida.addListener(_actualizar);
  }

  void _actualizar() => setState(() {});

  @override
  void dispose() {
    _partida.dispose();
    super.dispose();
  }

  void _agregar(int posicion) {
    final anterior = _partida.tablero.seleccion.length;
    if (_partida.tocar(posicion) &&
        anterior > 0 &&
        _partida.tablero.seleccion.length > anterior) {
      HapticFeedback.selectionClick();
    }
  }

  void _verificar() {
    final acierto = _partida.comprobar();
    if (acierto == true) HapticFeedback.mediumImpact();
    if (acierto == false) HapticFeedback.lightImpact();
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

  Color? _colorFijo(int posicion) {
    for (var i = 0; i < nivel.objetivos.length; i++) {
      if (_partida.tablero.encontradas[nivel.objetivos[i].texto]?.contains(
            posicion,
          ) ??
          false) {
        return _colores[i % _colores.length];
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final progreso =
        _partida.tablero.encontradas.length / nivel.objetivos.length;
    if (!_partida.desbloqueado) {
      return const AlojarioPage(
        titulo: 'Sopa de letras',
        subtitulo: 'Completa primero el nivel anterior.',
        barraInferior: false,
        children: [],
      );
    }
    final premio = _partida.premio;
    if (_partida.falloCarga) {
      return AlojarioPage(
        titulo: 'Sopa de letras',
        subtitulo: nivel.descripcion,
        pestanaActiva: 2,
        children: [
          Text(_partida.mensaje, textAlign: TextAlign.center),
          FilledButton.icon(
            onPressed: _partida.cargar,
            icon: const Icon(Icons.refresh),
            label: const Text('Recuperar partida'),
          ),
        ],
      );
    }
    return SalidaPartida(
      confirmar:
          !_partida.confirmado &&
          (_partida.tablero.seleccion.isNotEmpty ||
              _partida.tablero.encontradas.isNotEmpty),
      guardando: _partida.guardando,
      pendiente:
          _partida.pendiente ||
          (_partida.tablero.terminado && !_partida.confirmado),
      practica: _partida.practica,
      child: AlojarioPage(
        barraInferior: false,
        titulo: 'Sopa · Nivel ${nivel.numero}',
        subtitulo:
            '${nivel.descripcion} · ${ProgressionNiveles.dificultad(nivel.numero)} · ${_partida.confirmado
                ? 'Completado'
                : premio > 0
                ? '+$premio 💧'
                : 'Práctica'}',
        colorFondo: AppColors.crema,
        pestanaActiva: 2,
        children: [
          if (_partida.cargando || _partida.guardando)
            const LinearProgressIndicator(),
          if (_partida.pendiente && !_partida.tablero.terminado)
            TextButton.icon(
              onPressed: _partida.guardando ? null : _partida.guardar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar guardado'),
            ),
          AlojarioCard(
            child: Column(
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    const Text(
                      'PROGRESO',
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    Text(
                      '${_partida.tablero.encontradas.length} / ${nivel.objetivos.length}',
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
                    _partida.tablero.texto.isEmpty
                        ? 'Elige una letra'
                        : _partida.tablero.texto,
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
                        _agregar(i);
                      },
                      onPointerMove: (event) {
                        final i = _indiceEn(event.localPosition, lado);
                        if (i != null &&
                            (_partida.tablero.seleccion.isEmpty ||
                                i != _partida.tablero.seleccion.last)) {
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
                        _partida.cancelar();
                      },
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (_) {},
                        child: IgnorePointer(
                          child: AspectRatio(
                            aspectRatio: 1,
                            child: CustomPaint(
                              painter: _TrazoSopa(
                                List<int>.of(_partida.tablero.seleccion),
                                _n,
                                _partida.error ? Colors.red : AppColors.azulRio,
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
                    color:
                        _partida.tablero.encontradas.containsKey(
                          nivel.objetivos[i].texto,
                        )
                        ? _colores[i % _colores.length]
                        : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${_partida.tablero.encontradas.containsKey(nivel.objetivos[i].texto) ? '✓ ' : ''}'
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
              _partida.mensaje,
              key: ValueKey(_partida.mensaje),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: _partida.error
                    ? Colors.red.shade700
                    : AppColors.azulOscuro,
              ),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: Text(
              _partida.tablero.texto.isEmpty
                  ? 'Elige una letra'
                  : _partida.tablero.texto,
              key: ValueKey(_partida.tablero.texto),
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
                onPressed: _partida.tablero.seleccion.isEmpty
                    ? null
                    : _partida.deshacer,
                icon: const Icon(Icons.undo),
                label: const Text('DESHACER'),
              ),
              TextButton.icon(
                onPressed: _partida.tablero.seleccion.isEmpty
                    ? null
                    : _partida.cancelar,
                icon: const Icon(Icons.close),
                label: const Text('CANCELAR'),
              ),
              if (!_arrastrando)
                FilledButton(
                  onPressed: _partida.tablero.seleccion.isEmpty
                      ? null
                      : _verificar,
                  child: const Text('COMPROBAR'),
                ),
            ],
          ),
          if (_partida.tablero.terminado) ...[
            const SizedBox(height: 16),
            VictoriaSopa(
              repetir: () => reemplazarPagina(
                context,
                SopaLetrasPage(nivel: nivel.numero),
              ),
              nivel: nivel.numero,
              guardando: _partida.guardando,
              confirmado: _partida.confirmado,
              reintentar: _partida.guardando || _partida.confirmado
                  ? null
                  : _partida.guardar,
              volverANiveles: _partida.guardando
                  ? null
                  : () => Navigator.of(context).maybePop(),
              siguiente:
                  _partida.confirmado &&
                      nivel.numero < ProgressionNiveles.maximo
                  ? () => reemplazarPagina(
                      context,
                      SopaLetrasPage(nivel: nivel.numero + 1),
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
    final seleccionada = _partida.tablero.seleccion.contains(index);
    final color =
        fija ??
        (_partida.error && seleccionada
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
                color: _partida.error && seleccionada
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
