import 'package:flutter/material.dart';
import '../navigation/salida_protegida.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/features/inicio/presentation/widgets/barra_navegacion.dart';

/// Elementos reutilizables del lenguaje visual de los frames ALOJARIO.
class AlojarioPage extends StatelessWidget {
  const AlojarioPage({
    super.key,
    required this.titulo,
    required this.subtitulo,
    required this.children,
    this.colorFondo = AppColors.fondo,
    this.mostrarSaldo = true,
    this.padding = const EdgeInsets.all(20),
    this.barraInferior = true,
    this.pestanaActiva = 1,
    this.guardando = false,
    this.avisoSalida,
  });
  final String titulo;
  final String subtitulo;
  final List<Widget> children;
  final Color colorFondo;
  final bool mostrarSaldo;
  final bool barraInferior;
  final int pestanaActiva;
  final bool guardando;
  final String? avisoSalida;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SalidaProtegida(
    guardando: guardando,
    aviso: avisoSalida,
    child: Scaffold(
      backgroundColor: colorFondo,
      bottomNavigationBar: barraInferior
          ? barraNavegacionRaiz(context, seleccionado: pestanaActiva)
          : null,
      body: SafeArea(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 430),
          curve: Curves.easeOutCubic,
          builder: (context, t, child) => Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, (1 - t) * 17),
              child: child,
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: padding,
                children: [
                  Row(
                    children: [
                      if (Navigator.of(context).canPop()) ...[
                        IconButton(
                          onPressed: guardando
                              ? null
                              : () => Navigator.of(context).maybePop(),
                          icon: const Icon(
                            Icons.arrow_back_ios_new,
                            color: AppColors.texto,
                          ),
                          tooltip: 'Volver',
                        ),
                        const SizedBox(width: 3),
                      ],
                      const Spacer(),
                      if (mostrarSaldo)
                        const Flexible(flex: 4, child: SaldoGotitas()),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Semantics(
                    header: true,
                    child: Text(
                      titulo,
                      style: const TextStyle(
                        fontSize: 29,
                        fontWeight: FontWeight.w900,
                        height: 1.10,
                        color: AppColors.texto,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitulo,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.azulOscuro,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class SaldoGotitas extends StatelessWidget {
  const SaldoGotitas({super.key});
  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: AppDependencies.jugadorController,
    builder: (context, child) => Container(
      key: const Key('saldo_gotitas'),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: Text(
              '💧 ${AppDependencies.jugadorController.gotitas}',
              key: ValueKey(AppDependencies.jugadorController.gotitas),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: AppColors.azulOscuro,
              ),
            ),
          ),
          if (!AppDependencies.usarSupabase)
            const Text(
              'DEMO · NO SE GUARDA EN SUPABASE',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.azulOscuro,
              ),
            ),
        ],
      ),
    ),
  );
}

/// El alto lo decide el contenido, incluso cuando aumenta el tamaño de letra.
class CuadriculaAdaptable extends StatelessWidget {
  const CuadriculaAdaptable({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, limites) {
      const espacio = 12.0;
      final minimo = MediaQuery.textScalerOf(context).scale(14) * 9;
      final columnas = ((limites.maxWidth + espacio) / (minimo + espacio))
          .floor()
          .clamp(1, 3);
      final ancho = (limites.maxWidth - espacio * (columnas - 1)) / columnas;
      return Wrap(
        spacing: espacio,
        runSpacing: espacio,
        children: [
          for (final tarjeta in children)
            SizedBox(width: ancho, child: tarjeta),
        ],
      );
    },
  );
}

/// Tarjetas con respuesta táctil ligera en toda la aplicación.
class AlojarioCard extends StatefulWidget {
  const AlojarioCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.onTap,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final Color color;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  @override
  State<AlojarioCard> createState() => _AlojarioCardState();
}

class _AlojarioCardState extends State<AlojarioCard> {
  bool _presionada = false;
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: widget.onTap == null
        ? null
        : (_) => setState(() => _presionada = true),
    onTapCancel: widget.onTap == null
        ? null
        : () => setState(() => _presionada = false),
    onTapUp: widget.onTap == null
        ? null
        : (_) => setState(() => _presionada = false),
    child: AnimatedScale(
      scale: _presionada ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOut,
      child: Semantics(
        button: widget.onTap != null ? true : null,
        child: Material(
          borderRadius: BorderRadius.circular(24),
          color: widget.color,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    ),
  );
}

class BotonAlojario extends StatelessWidget {
  const BotonAlojario({
    super.key,
    required this.texto,
    required this.onPressed,
    this.icono,
    this.color = AppColors.azulRio,
  });
  final String texto;
  final VoidCallback? onPressed;
  final IconData? icono;
  final Color color;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icono ?? Icons.arrow_forward_rounded),
      label: Text(
        texto,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
      ),
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(48, 56),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        backgroundColor: color,
        foregroundColor: AppColors.texto,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
    ),
  );
}

class TarjetaAccion extends StatelessWidget {
  const TarjetaAccion({
    super.key,
    required this.titulo,
    required this.descripcion,
    required this.icono,
    required this.onTap,
    this.color = AppColors.fondo,
    this.trailing,
  });
  final String titulo, descripcion;
  final IconData icono;
  final VoidCallback? onTap;
  final Color color;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AlojarioCard(
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: color,
            child: Icon(icono, color: AppColors.texto, size: 29),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 17,
                    color: AppColors.texto,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  descripcion,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.azulOscuro,
                  ),
                ),
              ],
            ),
          ),
          trailing ??
              const Icon(Icons.chevron_right, color: AppColors.azulOscuro),
        ],
      ),
    ),
  );
}

void avisoAlojario(BuildContext context, String mensaje) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(mensaje), duration: const Duration(seconds: 3)),
  );
}
