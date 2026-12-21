import 'package:alojario/core/navigation/navegacion.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:alojario/core/widgets/estado_contenido.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/gradient_background.dart';
import 'bienvenida.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/network/sesion_juego.dart';
import 'package:alojario/features/inicio/presentation/pages/inicio.dart';

/// Splash Flutter animado, posterior al splash nativo Android/iOS.
/// La breve espera es de presentación; no simula una petición de red.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.inicializar});
  final Future<void> Function() inicializar;
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation;
  late final Animation<double> _flotar;
  Timer? _timer;
  bool _listo = false;
  Object? _error;
  bool _preparando = false;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _flotar = Tween<double>(
      begin: -8,
      end: 8,
    ).animate(CurvedAnimation(parent: _animation, curve: Curves.easeInOut));
    _timer = Timer(const Duration(milliseconds: 2200), () {
      if (_listo) _irABienvenida();
    });
    _preparar();
  }

  Future<void> _preparar() async {
    if (_preparando) return;
    _preparando = true;
    if (_error != null) setState(() => _error = null);
    try {
      await widget.inicializar();
      if (!mounted) return;
      _listo = true;
      if (!_timer!.isActive) _irABienvenida();
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error);
    } finally {
      _preparando = false;
    }
  }

  void _irABienvenida() {
    if (!mounted || AppDependencies.sesion.value != EstadoAcceso.abierto) {
      return;
    }
    final j = AppDependencies.jugadorController.jugador;
    reemplazarPagina(
      context,
      j == null
          ? const Bienvenida()
          : Inicio(nombre: j.nombre, personaje: j.personaje),
      fundido: true,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _animation.stop();
      _animation.value = 0;
    } else if (!_animation.isAnimating) {
      _animation.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: GradientBackground(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedBuilder(
                  animation: _flotar,
                  child: Image.asset(
                    'assets/imagenes/goti.png',
                    height: 180,
                    fit: BoxFit.contain,
                    semanticLabel: 'Goti, guardián del agua',
                  ),
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, _flotar.value),
                    child: child,
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'ALOJARIO',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.azulOscuro,
                    fontSize: 39,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'GUARDIANES DEL AGUA DE LOJA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.texto,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 32),
                if (_error != null) ...[
                  EstadoContenido.fallo(
                    _error,
                    'No pudimos preparar tu aventura. Inténtalo otra vez.',
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: _preparar,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ] else ...[
                  const SizedBox(
                    width: 34,
                    height: 34,
                    child: CircularProgressIndicator(strokeWidth: 3.5),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Preparando tu aventura…',
                    style: TextStyle(color: AppColors.azulOscuro, fontSize: 15),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
