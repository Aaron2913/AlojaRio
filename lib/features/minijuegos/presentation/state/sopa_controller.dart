import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:alojario/core/error/app_exception.dart';
import 'package:alojario/features/jugador/presentation/state/jugador_controller.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import '../../domain/entities/tablero_sopa.dart';
import '../../domain/progression_niveles.dart';

class SopaController extends ChangeNotifier {
  SopaController(this._jugador, int numero)
    : tablero = TableroSopa(_jugador.catalogo.sopa[numero - 1]),
      practica = _jugador.completo(JuegoNivel.sopa.actividad(numero));

  final JugadorController _jugador;
  final TableroSopa tablero;
  final bool practica;
  bool _cerrado = false;
  bool _cargando = false;
  bool _guardando = false;
  bool _confirmado = false;
  bool _pendiente = false;
  bool _falloCarga = false;
  Timer? _avisoError;
  String _mensaje = _instruccion;
  static const _instruccion = 'Toca letras seguidas o desliza sobre ellas';

  bool get cargando => _cargando;
  bool get guardando => _guardando;
  bool get confirmado => _confirmado;
  bool get pendiente => _pendiente;
  bool get falloCarga => _falloCarga;
  String get mensaje => _mensaje;
  bool get error => _avisoError != null;
  bool get desbloqueado =>
      _jugador.desbloqueado(JuegoNivel.sopa, tablero.nivel.numero);
  int get premio =>
      _jugador.premioDisponible(JuegoNivel.sopa, tablero.nivel.numero);
  bool get _ocupado => _cerrado || cargando || guardando || !desbloqueado;
  bool get _editable => !_ocupado && !falloCarga && !tablero.terminado;

  Future<void> cargar() async {
    if (_ocupado || practica) return;
    _cargando = true;
    _falloCarga = false;
    notifyListeners();
    try {
      final progreso = await _jugador.cargarProgresoJuego(
        tablero.nivel.actividadId,
      );
      if (_cerrado) return;
      if (progreso != null) tablero.restaurar(progreso);
      _mensaje = tablero.terminado
          ? 'Tablero resuelto. Confirma el guardado para continuar.'
          : _instruccion;
    } catch (error) {
      _falloCarga = true;
      _mensaje = AppException.mensaje(
        error,
        'No pudimos recuperar tu partida. Inténtalo de nuevo.',
      );
    } finally {
      _cargando = false;
      if (!_cerrado) notifyListeners();
    }
  }

  bool tocar(int posicion) {
    if (!_editable) return false;
    if (error) _limpiar();
    if (!tablero.tocar(posicion)) return false;
    _mensaje = 'Sigue en línea recta';
    notifyListeners();
    return true;
  }

  void deshacer() {
    if (!_editable) return;
    tablero.deshacer();
    notifyListeners();
  }

  void _limpiar() {
    _avisoError?.cancel();
    _avisoError = null;
    tablero.cancelar();
    _mensaje = _instruccion;
  }

  void cancelar() {
    if (!_editable) return;
    _limpiar();
    notifyListeners();
  }

  bool? comprobar() {
    if (!_editable || tablero.seleccion.isEmpty || error) return null;
    final palabra = tablero.verificar();
    if (palabra == null) {
      _mensaje = '¡Buen intento! Sigue buscando';
      _avisoError = Timer(const Duration(milliseconds: 500), cancelar);
      notifyListeners();
      return false;
    }
    _mensaje = '¡Encontraste $palabra!';
    unawaited(guardar());
    return true;
  }

  Future<void> guardar() async {
    if (_ocupado || falloCarga || confirmado || tablero.encontradas.isEmpty) {
      return;
    }
    _guardando = true;
    notifyListeners();
    try {
      if (!practica) {
        await _jugador.guardarProgresoJuego(
          tablero.nivel.actividadId,
          tablero.guardar(),
        );
        if (_cerrado) return;
      }
      if (tablero.terminado) {
        // Al reintentar, confirmar solo después de persistir el tablero resuelto.
        final resultado = await _jugador.completarNivel(
          JuegoNivel.sopa,
          tablero.nivel.numero,
        );
        _confirmado = true;
        _mensaje = '¡Nivel superado! ${resultado.mensajePremio}';
      } else if (_pendiente) {
        _mensaje = '¡Progreso guardado!';
      }
      _pendiente = false;
    } catch (error) {
      _pendiente = true;
      _mensaje = AppException.mensaje(
        error,
        tablero.terminado
            ? 'Nivel completo. Falta confirmar el guardado.'
            : 'Tu palabra sigue aquí. Falta guardar la partida.',
      );
    } finally {
      _guardando = false;
      if (!_cerrado) notifyListeners();
    }
  }

  @override
  void dispose() {
    _cerrado = true;
    _avisoError?.cancel();
    super.dispose();
  }
}
