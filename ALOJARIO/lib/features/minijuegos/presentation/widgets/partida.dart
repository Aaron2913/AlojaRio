import 'package:alojario/features/trivia/domain/reglas_trivia.dart';
import 'package:alojario/core/navigation/navegacion.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import '../../domain/progression_niveles.dart';

/// Solo se retoman pasos confirmados. Al repetir un nivel ya acreditado,
/// el tablero empieza limpio y el historial queda intacto.
mixin PartidaConAvance<T extends StatefulWidget> on State<T> {
  late final JuegoNivel? _juego;
  late final int _nivel;
  late final String _clave;
  late final void Function(Map<String, dynamic>) _restaurar;
  bool _cargando = false;
  bool _practica = false;
  String? _errorLectura;
  Map<String, dynamic>? _pendiente;
  bool _fallo = false;
  bool _recuperada = false;
  final _control = AppDependencies.jugadorController;

  void iniciarAvance(
    JuegoNivel? juego,
    int nivel,
    void Function(Map<String, dynamic>) restaurar,
  ) {
    _juego = juego;
    _nivel = nivel;
    _clave = juego?.actividad(nivel) ?? 'trivia_clasica';
    _restaurar = restaurar;
    _practica = _control.completo(
      juego == null ? ProgressionNiveles.triviaClasica : _clave,
    );
    if (!_practica && (juego == null || _control.desbloqueado(juego, nivel))) {
      _cargarAvance();
    }
  }

  Future<void> _cargarAvance() async {
    _cargando = true;
    try {
      final datos = await _control.cargarProgresoJuego(_clave);
      if (!mounted) return;
      if (datos != null) {
        // La primera publicación precede al campo edicion. Las publicaciones
        // posteriores conservan el formato de partida mientras version sea 1.
        final edicion = datos.containsKey('edicion') ? datos['edicion'] : 1;
        if (datos['version'] != 1 ||
            datos['nivel'] != _nivel ||
            edicion is! int ||
            edicion < 1 ||
            edicion > _control.catalogo.revision) {
          throw const AppException(
            'Esta partida requiere otra versión del juego. Conservamos tu avance.',
          );
        }
        _restaurar(datos);
        _recuperada = true;
      }
      _errorLectura = null;
    } catch (error) {
      _errorLectura = AppException.mensaje(
        error,
        'No pudimos recuperar tu partida.',
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> guardarPaso(Map<String, dynamic> paso) async {
    if (_practica ||
        _cargando ||
        _errorLectura != null ||
        _control.completo(_clave)) {
      return;
    }
    _recuperada = false;
    final estado = {
      ...paso,
      'nivel': _nivel,
      'version': 1,
      'edicion': _control.catalogo.revision,
    };
    _pendiente = estado;
    _fallo = false;
    try {
      await _control.guardarProgresoJuego(_clave, estado);
      if (mounted && identical(_pendiente, estado)) {
        setState(() => _pendiente = null);
      }
    } catch (_) {
      if (mounted && identical(_pendiente, estado)) {
        setState(() => _fallo = true);
      }
    }
  }

  Widget partida({
    required bool iniciada,
    required bool guardando,
    required String titulo,
    required String subtitulo,
    required List<Widget> children,
    bool terminada = false,
    bool borrador = false,
    bool mostrarPremio = true,
  }) {
    final juego = _juego;
    final bloqueado = juego != null && !_control.desbloqueado(juego, _nivel);
    final premio = juego == null
        ? (_control.jugador?.cobro(ProgressionNiveles.triviaClasica) == true
              ? 0
              : _control.catalogo.premio(ProgressionNiveles.triviaClasica))
        : _control.premioDisponible(juego, _nivel);
    final detalle = juego == null
        ? 'Clásica · ${ReglasTrivia.clasica} preguntas'
        : 'Nivel $_nivel de ${ProgressionNiveles.maximo} · ${ProgressionNiveles.dificultad(_nivel)}';
    return SalidaPartida(
      confirmar: iniciada && !terminada,
      guardando: guardando,
      pendiente: _pendiente != null,
      borrador: borrador,
      practica: _practica || _control.completo(_clave),
      child: AlojarioPage(
        titulo: titulo,
        subtitulo: subtitulo,
        barraInferior: false,
        pestanaActiva: 2,
        children: [
          if (bloqueado)
            const Text('Completa primero los niveles anteriores.')
          else if (_cargando)
            const LinearProgressIndicator(semanticsLabel: 'Recuperando partida')
          else if (_errorLectura != null) ...[
            Text(_errorLectura!),
            FilledButton(
              onPressed: () {
                setState(() => _cargando = true);
                _cargarAvance();
              },
              child: const Text('Recuperar partida'),
            ),
          ] else ...[
            if (!terminada) ...[
              Text(
                '$detalle${!mostrarPremio
                    ? ''
                    : premio > 0
                    ? ' · +$premio 💧'
                    : ' · Práctica sin premio adicional'}',
                style: const TextStyle(
                  color: AppColors.azulOscuro,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (_recuperada) const Text('Retomamos tu partida.'),
              if (_fallo && _pendiente != null && !guardando)
                TextButton.icon(
                  onPressed: () {
                    final paso = _pendiente;
                    if (paso != null) {
                      guardarPaso(paso);
                    }
                  },
                  icon: const Icon(Icons.sync),
                  label: const Text('Falta guardar el avance. Reintentar'),
                ),
              const SizedBox(height: 14),
            ],
            ...children,
          ],
        ],
      ),
    );
  }
}

class SalidaPartida extends StatefulWidget {
  const SalidaPartida({
    super.key,
    required this.child,
    required this.confirmar,
    required this.guardando,
    this.pendiente = false,
    this.practica = false,
    this.borrador = false,
  });
  final Widget child;
  final bool confirmar, guardando, pendiente, practica, borrador;

  @override
  State<SalidaPartida> createState() => _SalidaPartidaState();
}

class _SalidaPartidaState extends State<SalidaPartida> {
  bool _dialogo = false;
  Future<void> _salir() async {
    if (_dialogo || widget.guardando || !rutaActiva(context)) return;
    _dialogo = true;
    final salir = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: const Text('¿Salir de la partida?'),
        content: Text(
          widget.borrador
              ? 'Si sales, perderás las respuestas que todavía no has comprobado.'
              : widget.practica
              ? 'La próxima práctica empezará desde el inicio.'
              : widget.pendiente
              ? 'Falta confirmar el último avance. Si sales, podrías perderlo.'
              : 'Podrás retomar el último paso guardado.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Salir'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Seguir jugando'),
          ),
        ],
      ),
    );
    _dialogo = false;
    if (mounted && salir == true && !widget.guardando && rutaActiva(context)) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !widget.confirmar && !widget.guardando,
    onPopInvokedWithResult: (salio, _) {
      if (!salio) _salir();
    },
    child: widget.child,
  );
}

/// Reemplaza solo la partida actual. Atrás conserva la pantalla de origen.
class AccionesNivel extends StatelessWidget {
  const AccionesNivel({
    super.key,
    required this.juego,
    required this.nivel,
    required this.crear,
    this.volver = 'VOLVER A JUEGOS',
  });
  final JuegoNivel juego;
  final int nivel;
  final Widget Function(int) crear;
  final String volver;
  @override
  Widget build(BuildContext context) {
    void abrir(int n) {
      if (ModalRoute.of(context)?.isCurrent != true ||
          !AppDependencies.jugadorController.desbloqueado(juego, n)) {
        return;
      }
      reemplazarPagina(context, crear(n));
    }

    return Column(
      children: [
        if (nivel < ProgressionNiveles.maximo &&
            AppDependencies.jugadorController.desbloqueado(juego, nivel + 1))
          BotonAlojario(
            texto: 'SIGUIENTE NIVEL',
            onPressed: () => abrir(nivel + 1),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => abrir(nivel),
          icon: const Icon(Icons.replay),
          label: const Text('Volver a jugar'),
        ),
        TextButton(
          onPressed: () => Navigator.maybePop(context),
          child: Text(volver),
        ),
      ],
    );
  }
}
