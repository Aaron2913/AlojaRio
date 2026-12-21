import 'package:alojario/core/navigation/navegacion.dart';
import 'package:alojario/core/navigation/salida_protegida.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/widgets/personaje_estilo.dart';
import 'package:alojario/features/inicio/presentation/widgets/barra_navegacion.dart';
import 'package:alojario/features/explorar/presentation/pages/sector_tebaida.dart';
import 'package:alojario/features/minijuegos/presentation/pages/clasifica_residuos.dart';
import 'package:alojario/features/minijuegos/presentation/pages/mito_verdad.dart';
import 'package:alojario/features/minijuegos/presentation/pages/memoria_parejas.dart';
import 'package:alojario/features/minijuegos/presentation/pages/sopa_letras.dart';
import 'package:alojario/features/trivia/presentation/pages/trivia_niveles.dart';
import 'package:alojario/features/sauces_norte/presentation/pages/guardianes_sauces_norte.dart';
import '../../barrio_dependencies.dart';
import '../widgets/foto_barrio.dart';
import '../../domain/entities/barrio.dart';

/// Una historia por barrio, preguntas breves y un juego que ya existe.
/// Al terminar se guarda un evento de progreso en Supabase.
class HistoriaBarrioPage extends StatefulWidget {
  const HistoriaBarrioPage({super.key, required this.barrioId});
  final String barrioId;
  @override
  State<HistoriaBarrioPage> createState() => _HistoriaBarrioPageState();
}

class _HistoriaBarrioPageState extends State<HistoriaBarrioPage> {
  late final Barrio barrio;
  int _escena = 0;
  bool? _respuesta;
  bool _guardando = false;
  String? _error;
  @override
  void initState() {
    super.initState();
    barrio = BarrioDependencies.obtener.obtener(widget.barrioId);
    final avance = AppDependencies.jugadorController.pasosMapa(
      'historia_${barrio.id}',
    );
    if (avance.length < barrio.escenas.length) _escena = avance.length;
  }

  bool get ultima => _escena == barrio.escenas.length - 1;
  bool get esSauces => barrio.id == 'sauces_i' || barrio.id == 'sauces_ii';
  Color get color => switch (barrio.zonaId) {
    1 => AppColors.naturaleza,
    2 => AppColors.recompensa,
    _ => AppColors.juegos,
  };

  Widget _destino() => switch (barrio.juego) {
    'tebaida' => const SectorTebaidaPage(),
    'clasifica' => const ClasificaResiduosPage(),
    'sopa' => const SopaLetrasPage(),
    'memoria' => const MemoriaParejasPage(),
    'niveles' => const TriviaNivelesPage(),
    _ => const MitoVerdadPage(),
  };

  Future<void> _continuar() async {
    if (_guardando || (ultima && _respuesta == null)) return;
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      if (!ultima) {
        final c = AppDependencies.jugadorController;
        final id = 'historia_${barrio.id}';
        await c.guardarPasoMapa(id, _escena);
        if (!mounted) return;
        setState(() {
          _escena = c.completo(id) ? _escena + 1 : c.pasosMapa(id).length;
          _respuesta = null;
        });
        return;
      }
      // Sin recompensa adicional: evita duplicar gotitas.
      // El identificador del barrio queda guardado en player_activities.
      await AppDependencies.jugadorController.completarReto(
        'historia_${barrio.id}',
        premio: 0,
      );
      if (!mounted) return;
      reemplazarPagina(context, _destino());
    } catch (e) {
      if (mounted) {
        setState(
          () => _error =
              'No pudimos guardar tu historia. Comprueba tu conexión e inténtalo nuevamente.',
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) =>
      SalidaProtegida(guardando: _guardando, child: _historia(context));

  Widget _historia(BuildContext context) {
    final escena = barrio.escenas[_escena];
    final mascota =
        AppDependencies.jugadorController.jugador?.personaje ?? 'Goti';
    return Scaffold(
      backgroundColor: AppColors.crema,
      bottomNavigationBar: barraNavegacionRaiz(context, seleccionado: 1),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(19, 8, 19, 29),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Volver',
                  onPressed: _guardando
                      ? null
                      : () => Navigator.maybePop(context),
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: AppColors.azulOscuro,
                  ),
                ),
                const Spacer(),
                Chip(
                  label: Text(
                    'HISTORIA ${_escena + 1}/${barrio.escenas.length}',
                  ),
                  backgroundColor: Colors.white,
                  side: BorderSide.none,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              barrio.nombre,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 27,
                color: AppColors.texto,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '🌊 ${barrio.rio}  •  Zona ${barrio.zonaId}',
              style: const TextStyle(color: AppColors.azulOscuro, fontSize: 13),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Hero(
                tag: 'foto_${barrio.id}',
                child: FotoBarrio(barrio, height: 174),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Fuente: Periódico urbanístico de Loja (enero 2026), pág. ${barrio.paginaFuente}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: AppColors.azulOscuro),
            ),
            const SizedBox(height: 14),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: 0,
                end: (_escena + 1) / barrio.escenas.length,
              ),
              duration: const Duration(milliseconds: 400),
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 9,
                color: color,
                backgroundColor: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 470),
              transitionBuilder: (child, a) => FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(.21, 0),
                    end: Offset.zero,
                  ).animate(a),
                  child: child,
                ),
              ),
              child: Container(
                key: ValueKey(_escena),
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: color, width: 2),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            escena.emoji,
                            style: const TextStyle(fontSize: 38),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            escena.titulo,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: AppColors.texto,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            escena.texto,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.texto,
                              height: 1.42,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: .97, end: 1.05),
                      duration: const Duration(milliseconds: 850),
                      builder: (_, scale, child) =>
                          Transform.scale(scale: scale, child: child),
                      child: PersonajeEstilo(
                        personaje: mascota,
                        ancho: 72,
                        alto: 85,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (ultima) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5F7FF),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    const Text(
                      '🧠 MINI RETO',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.texto,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      barrio.pregunta,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: AppColors.texto,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _opcion(true, '¡SÍ!')),
                        const SizedBox(width: 9),
                        Expanded(child: _opcion(false, '¡NO!')),
                      ],
                    ),
                    if (_respuesta != null) ...[
                      const SizedBox(height: 12),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        child: Text(
                          '${_respuesta == barrio.respuestaCorrecta ? '🌟 ¡Bien!' : '💡 Aprendamos:'} ${barrio.explicacion}',
                          key: ValueKey(_respuesta),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.texto,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            if (esSauces && ultima) ...[
              const SizedBox(height: 16),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .88, end: 1),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutBack,
                builder: (_, escala, child) =>
                    Transform.scale(scale: escala, child: child),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFDDF5FF), Color(0xFFE7F8D9)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(color: AppColors.azulRio, width: 2),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: FotoBarrio(barrio, width: 92, height: 75),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              '¡MISIÓN ESPECIAL!\nAyudemos a Sauces Norte',
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 17,
                                color: AppColors.texto,
                              ),
                            ),
                          ),
                          PersonajeEstilo(
                            personaje: mascota,
                            ancho: 52,
                            alto: 65,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _guardando
                            ? null
                            : () => abrirPagina<void>(
                                context,
                                const GuardianesSaucesNortePage(),
                              ),
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: const Text('¡COMENZAR AVENTURA!'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 17),
            FilledButton.icon(
              onPressed: _guardando || (ultima && _respuesta == null)
                  ? null
                  : _continuar,
              icon: _guardando
                  ? const SizedBox(
                      height: 17,
                      width: 17,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      ultima
                          ? Icons.sports_esports
                          : Icons.arrow_forward_rounded,
                    ),
              label: Text(
                ultima
                    ? '¡JUGAR Y AYUDAR AL RÍO!'
                    : '¡SIGUIENTE DESCUBRIMIENTO!',
              ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.azulRio,
                foregroundColor: AppColors.texto,
                minimumSize: const Size.fromHeight(58),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _opcion(bool valor, String titulo) => OutlinedButton(
    onPressed: _guardando ? null : () => setState(() => _respuesta = valor),
    style: OutlinedButton.styleFrom(
      backgroundColor: _respuesta == valor ? color : Colors.white,
      foregroundColor: AppColors.texto,
      side: BorderSide(color: color, width: 2),
      minimumSize: const Size(0, 48),
    ),
    child: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w900)),
  );
}
