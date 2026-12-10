import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/features/jugador/domain/usecases/otorgar_gotitas.dart';
import '../../data/datasources/sopa_letras_local_datasource.dart';
import '../../domain/entities/palabra_oculta.dart';
import '../../domain/usecases/validar_trayecto_letras.dart';

/// Frame 21. Cada casilla tiene una posición; se resaltan letras mientras
/// se seleccionan y se mantienen coloreadas las palabras ya encontradas.
class SopaLetrasPage extends StatefulWidget {
  const SopaLetrasPage({super.key});
  @override
  State<SopaLetrasPage> createState() => _SopaLetrasPageState();
}

class _SopaLetrasPageState extends State<SopaLetrasPage> {
  static const filas = SopaLetrasLocalDataSource.filas;
  static const metas = SopaLetrasLocalDataSource.objetivos;
  static const colores = <Color>[
    Color(0xFF8BD9F7), // Agua: azul
    Color(0xFFFFE187), // Loja: amarillo
    Color(0xFFB9EEC9), // Río: verde
    Color(0xFFDCC5FF), // Sol: violeta
    Color(0xFFFFC7AE), // Tuga: coral
  ];
  static const validator = ValidarTrayectoLetras();
  final List<int> _seleccion = [];
  final Map<String, List<int>> _encontradas = {};
  bool _guardando = false;
  bool _cargando = true;
  bool _premioGuardado = false;

  @override
  void initState() {
    super.initState();
    _cargarPalabras();
  }

  Future<void> _cargarPalabras() async {
    try {
      final progreso = await AppDependencies.jugadorController
        .cargarProgresoJuego('sopa_letras');
      final palabras = progreso?['encontradas'];
      if (palabras is List) {
        for (final objetivo in metas) {
          if (palabras.contains(objetivo.texto)) {
            _encontradas[objetivo.texto] = objetivo.posiciones;
          }
        }
      }
      _premioGuardado = AppDependencies.jugadorController.completo('sopa_letras');
    } catch (e) {
      _mensaje = 'No se pudo recuperar la partida desde Supabase.';
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _guardarPalabras() async {
    await AppDependencies.jugadorController.guardarProgresoJuego(
      'sopa_letras', {'encontradas': _encontradas.keys.toList()},
    );
  }

  Future<void> _guardarPremio() async {
    if (_guardando || _premioGuardado) return;
    setState(() => _guardando = true);
    try {
      await _guardarPalabras();
      final nuevo = await AppDependencies.jugadorController.completarReto(
        'sopa_letras', premio: PremiosGotitas.sopa,
      );
      if (!mounted) return;
      setState(() {
        _premioGuardado = true;
        _mensaje = nuevo ? '¡Encontraste todas! Ganaste 20 gotitas 💧'
            : '¡Completaste todas! Esta recompensa ya se había registrado.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _mensaje =
        'No se guardó en Supabase. Toca REINTENTAR GUARDADO cuando tengas conexión.');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }
  String _mensaje = 'Toca letras seguidas para formar una palabra';
  bool get _terminado => _encontradas.length == metas.length;
  String get _texto => _seleccion
      .map((i) => filas[i ~/ 5][i % 5]).join();

  String _normalizar(String text) => text.replaceAll('Í', 'I');

  void _tocar(int posicion) {
    if (_terminado || _guardando || _cargando) return;
    if (_encontradas.values.any((indices) => indices.contains(posicion))) {
      setState(() => _mensaje = '¡Esa letra ya está en una palabra encontrada!');
      return;
    }
    if (!validator(_seleccion, posicion, columnas: 5)) {
      HapticFeedback.selectionClick();
      setState(() => _mensaje = 'Elige letras vecinas en la misma dirección');
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _seleccion.add(posicion);
      _mensaje = '¡Muy bien! Sigue formando la palabra';
    });
  }

  Future<void> _verificar() async {
    final original = _normalizar(_texto);
    PalabraOculta? encontrada;
    for (final objetivo in metas) {
      final nombre = _normalizar(objetivo.texto);
      if (!_encontradas.containsKey(objetivo.texto) &&
          (original == nombre || original == nombre.split('').reversed.join()) &&
          (_seleccion.join(',') == objetivo.posiciones.join(',') ||
           _seleccion.reversed.join(',') == objetivo.posiciones.join(','))) {
        encontrada = objetivo;
        break;
      }
    }
    if (encontrada == null) {
      HapticFeedback.lightImpact();
      setState(() {
        _seleccion.clear();
        _mensaje = 'Esta vez no. ¡Prueba otra palabra!';
      });
      return;
    }

    final palabra = encontrada.texto;
    setState(() {
      _encontradas[palabra] = List<int>.from(_seleccion);
      _seleccion.clear();
      _mensaje = '¡Encontraste $palabra! 🎉';
    });
    HapticFeedback.mediumImpact();
    if (_terminado) {
      await _guardarPremio();
    } else {
      try {
        await _guardarPalabras();
      } catch (e) {
        if (mounted) setState(() => _mensaje =
          'Palabra marcada, pero no guardada en la nube. Comprueba Internet.');
      }
    }
  }

  Color? _colorFijo(int posicion) {
    for (int i = 0; i < metas.length; i++) {
      if (_encontradas[metas[i].texto]?.contains(posicion) ?? false) {
        return colores[i];
      }
    }
    return null;
  }

  Widget _casilla(int index) {
    final letra = filas[index ~/ 5][index % 5];
    final fija = _colorFijo(index);
    final seleccionada = _seleccion.contains(index);
    final fondo = fija ?? (seleccionada ? AppColors.azulRio : Colors.white);
    return Semantics(
      button: true,
      label: 'Fila ${index ~/ 5 + 1}, columna ${index % 5 + 1}, letra $letra'
          '${fija != null ? ', encontrada' : seleccionada ? ', seleccionada' : ''}',
      child: GestureDetector(
        key: Key('sopa_casilla_$index'),
        onTap: () => _tocar(index),
        child: AnimatedScale(
          scale: seleccionada ? 1.06 : 1,
          duration: const Duration(milliseconds: 150),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: fondo,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: seleccionada ? AppColors.azulOscuro
                  : fija != null ? fija.withValues(alpha: 0.95) : const Color(0xFFB8DEEF),
                width: seleccionada ? 3 : 1.5,
              ),
              boxShadow: seleccionada
                ? [BoxShadow(color: AppColors.azulRio.withValues(alpha: 0.25),
                    blurRadius: 9, offset: const Offset(0, 3))]
                : null,
            ),
            alignment: Alignment.center,
            child: Text(letra, style: const TextStyle(
              fontSize: 21, color: AppColors.texto, fontWeight: FontWeight.w900,
            )),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: 'Sopa de letras',
    subtitulo: '¡Cada palabra ilumina el río!',
    colorFondo: AppColors.crema,
    children: [
      const Center(child: Text('JUEGO · +20 💧', style: TextStyle(
        color: AppColors.azulOscuro, fontWeight: FontWeight.w900))),
      const SizedBox(height: 15),
      if (_cargando) const LinearProgressIndicator(),
      AlojarioCard(child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('PALABRAS ENCONTRADAS', style: TextStyle(
            fontSize: 12, color: AppColors.texto, fontWeight: FontWeight.w900)),
          Text('${_encontradas.length} / ${metas.length}', style: const TextStyle(
            color: AppColors.azulOscuro, fontWeight: FontWeight.w900)),
        ]),
        const SizedBox(height: 9),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: _encontradas.length / metas.length),
          duration: const Duration(milliseconds: 450),
          builder: (context, value, _) => LinearProgressIndicator(
            value: value, minHeight: 11, borderRadius: BorderRadius.circular(9),
            backgroundColor: AppColors.fondo, color: AppColors.naturaleza,
          ),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          key: const Key('sopa_tablero'),
          itemCount: filas.length * 5,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5, mainAxisSpacing: 6, crossAxisSpacing: 6,
            childAspectRatio: 1,
          ),
          itemBuilder: (_, i) => _casilla(i),
        ),
      ])),
      const SizedBox(height: 12),
      AlojarioCard(color: AppColors.fondo, child: Column(children: [
        const Text('TU SELECCIÓN', style: TextStyle(
          color: AppColors.azulOscuro, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        AnimatedSwitcher(duration: const Duration(milliseconds: 220),
          child: Text(_texto.isEmpty ? 'Toca la primera letra' : _texto,
            key: ValueKey(_texto),
            style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900,
              color: AppColors.texto))),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          TextButton(onPressed: _seleccion.isEmpty ? null
            : () => setState(() => _seleccion.removeLast()),
            child: const Text('DESHACER')),
          TextButton(onPressed: _seleccion.isEmpty ? null
            : () => setState(() => _seleccion.clear()),
            child: const Text('BORRAR')),
          FilledButton(onPressed: _seleccion.isEmpty || _guardando ? null : _verificar,
            child: const Text('COMPROBAR')),
        ]),
      ])),
      const SizedBox(height: 12),
      Wrap(spacing: 9, runSpacing: 9, alignment: WrapAlignment.center,
        children: [for (int i = 0; i < metas.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
            decoration: BoxDecoration(
              color: _encontradas.containsKey(metas[i].texto)
                  ? colores[i] : Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text('${_encontradas.containsKey(metas[i].texto) ? '✓ ' : ''}${metas[i].texto}',
              style: const TextStyle(color: AppColors.texto,
                fontWeight: FontWeight.w900)),
          ),
        ],
      ),
      const SizedBox(height: 12),
      AnimatedSwitcher(duration: const Duration(milliseconds: 240),
        child: Text(_mensaje, key: ValueKey(_mensaje),
          textAlign: TextAlign.center, style: const TextStyle(
            fontSize: 15, color: AppColors.azulOscuro, fontWeight: FontWeight.w800))),
      if (_terminado) ...[
        const SizedBox(height: 14),
        if (!_premioGuardado) BotonAlojario(
          texto: _guardando ? 'GUARDANDO…' : 'REINTENTAR GUARDADO',
          onPressed: _guardando ? null : _guardarPremio,
        ),
        if (_premioGuardado) BotonAlojario(
          texto: 'VOLVER A JUEGOS',
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ],
  );
}
