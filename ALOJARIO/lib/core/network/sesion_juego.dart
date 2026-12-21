import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../error/app_exception.dart';
import 'network_config.dart';

enum EstadoAcceso {
  abierto,
  sinCuenta,
  entrando,
  interrumpido,
  cerrando,
  cerrado,
  sinConfirmar,
}

/// La pantalla de arranque solo carga datos tras comprobar la sesión.
/// Una pérdida de identidad invalida también las operaciones que estaban en cola.
class SesionJuego extends ValueNotifier<EstadoAcceso>
    with WidgetsBindingObserver {
  SesionJuego(this._invalidar) : super(EstadoAcceso.abierto);

  final VoidCallback _invalidar;
  GoTrueClient? _auth;
  StreamSubscription<AuthState>? _eventos;
  Timer? _vencimiento;
  Future<void>? _renovando;
  String? _usuario;
  int _generacion = 0;
  bool _descartada = false;
  int get generacion => _generacion;
  bool get haySesion => _auth?.currentSession != null;
  bool get ocupado =>
      value == EstadoAcceso.entrando || value == EstadoAcceso.cerrando;

  void observar(GoTrueClient auth) {
    if (identical(auth, _auth)) return;
    if (_auth != null) {
      throw StateError('Ya se vinculó una fuente de autenticación.');
    }
    _auth = auth;
    WidgetsBinding.instance.addObserver(this);
    _eventos = auth.onAuthStateChange.listen(
      (cambio) {
        if (_descartada || ocupado) return;
        if (value != EstadoAcceso.abierto) {
          // También puede cambiar la cuenta desde otra pestaña.
          notifyListeners();
          return;
        }
        if (cambio.event == AuthChangeEvent.signedOut) {
          bloquear();
        } else if (_usuario != null) {
          _comprobar();
        }
      },
      onError: (Object error, StackTrace stack) {
        if (_descartada || ocupado || value != EstadoAcceso.abierto) return;
        final actual = auth.currentSession;
        if (actual == null || actual.isExpired || actual.user.id != _usuario) {
          bloquear();
        }
      },
    );
  }

  void bloquear([EstadoAcceso estado = EstadoAcceso.interrumpido]) {
    if (_descartada ||
        (value != EstadoAcceso.abierto && estado != EstadoAcceso.cerrando)) {
      return;
    }
    _generacion++;
    _usuario = null;
    _vencimiento?.cancel();
    _renovando = null;
    _invalidar();
    value = estado;
  }

  void _comprobar() {
    final actual = _auth?.currentSession;
    if (actual == null ||
        actual.user.id != _usuario ||
        actual.expiresAt == null) {
      bloquear();
      return;
    }
    if (actual.isExpired) {
      // Al reanudar con una sesión vencida se retiran todas las rutas privadas.
      bloquear();
      // Renovar únicamente la identidad existente. Si se perdió el acceso,
      // la creación de otro invitado sigue requiriendo una pulsación explícita.
      if (_auth?.currentSession?.user.id == actual.user.id) {
        unawaited(entrar());
      }
      return;
    }
    _programar(actual);
  }

  void _programar(Session sesion) {
    _vencimiento?.cancel();
    final expira = DateTime.fromMillisecondsSinceEpoch(
      sesion.expiresAt! * 1000,
    );
    _vencimiento = Timer(expira.difference(DateTime.now()), _comprobar);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _usuario != null &&
        value == EstadoAcceso.abierto) {
      _comprobar();
    }
  }

  /// Una sesión nueva solo se crea tras pulsar «Jugar como invitado».
  Future<void> preparar() async {
    final actual = _auth?.currentSession;
    if (value != EstadoAcceso.abierto) throw AppException.sesion;
    if (actual == null) {
      bloquear(
        _usuario == null ? EstadoAcceso.sinCuenta : EstadoAcceso.interrumpido,
      );
      throw AppException.sesion;
    }
    _usuario ??= actual.user.id;
    await asegurar(_generacion);
  }

  String usuario(int acceso) {
    if (_descartada || acceso != _generacion || value != EstadoAcceso.abierto) {
      throw AppException.sesion;
    }
    final id = _auth?.currentSession?.user.id;
    if (id == null || id.isEmpty || id != _usuario) {
      bloquear();
      throw AppException.sesion;
    }
    return id;
  }

  Future<void> asegurar(int acceso) async {
    usuario(acceso);
    final actual = _auth!.currentSession!;
    if (actual.isExpired || actual.expiresAt == null) {
      await (_renovando ??= _renovar(acceso).whenComplete(() {
        if (acceso == _generacion) _renovando = null;
      }));
    }
    usuario(acceso);
    final vigente = _auth!.currentSession!;
    if (vigente.isExpired || vigente.expiresAt == null) {
      bloquear();
      throw AppException.sesion;
    }
    _programar(vigente);
  }

  Future<void> _renovar(int acceso) async {
    try {
      await NetworkConfig.esperar(_auth!.refreshSession());
    } catch (_) {
      if (acceso == _generacion) bloquear();
      throw AppException.sesion;
    }
  }

  Future<void> entrar() async {
    if (_descartada || ocupado || value == EstadoAcceso.abierto) return;
    final auth = _auth!;
    final anterior = auth.currentSession;
    value = EstadoAcceso.entrando;
    try {
      final respuesta = await NetworkConfig.esperar(
        anterior == null ? auth.signInAnonymously() : auth.refreshSession(),
      );
      if (_descartada) return;
      final actual = auth.currentSession;
      if (actual == null ||
          actual.expiresAt == null ||
          actual.isExpired ||
          respuesta.session?.user.id != actual.user.id ||
          (anterior != null && anterior.user.id != actual.user.id)) {
        throw AppException.sesion;
      }
      _usuario = actual.user.id;
      _programar(actual);
      value = EstadoAcceso.abierto;
    } catch (_) {
      if (!_descartada) value = EstadoAcceso.interrumpido;
    }
  }

  Future<void> salir() async {
    if (_descartada || ocupado || _auth == null) return;
    if (_usuario != null && _auth!.currentSession?.user.id != _usuario) {
      bloquear();
      return;
    }
    bloquear(EstadoAcceso.cerrando);
    try {
      await NetworkConfig.esperar(_auth!.signOut(scope: SignOutScope.local));
      if (!_descartada) {
        value = haySesion ? EstadoAcceso.interrumpido : EstadoAcceso.cerrado;
      }
    } catch (_) {
      if (!_descartada) value = EstadoAcceso.sinConfirmar;
    }
  }

  @override
  void dispose() {
    _descartada = true;
    _vencimiento?.cancel();
    _eventos?.cancel();
    if (_auth != null) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
