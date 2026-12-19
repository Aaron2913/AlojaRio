import 'package:alojario/features/minijuegos/presentation/widgets/partida.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';

class _Carta {
  const _Carta(this.nombre, this.pareja, this.icono);
  final String nombre;
  final int pareja;
  final IconData icono;
}

class MemoriaParejasPage extends StatefulWidget {
  const MemoriaParejasPage({super.key, this.nivel = 1});
  final int nivel;
  @override
  State<MemoriaParejasPage> createState() => _MemoriaParejasPageState();
}

class _MemoriaParejasPageState extends State<MemoriaParejasPage>
    with PartidaConAvance<MemoriaParejasPage> {
  late final List<_Carta> cartas;
  final descubiertas = <int>{};
  final resueltas = <int>{};
  int? primera;
  int intentos = 0;
  bool bloqueadas = false;
  bool guardando = false;
  bool guardado = false;
  String mensaje = '¡Encuentra las parejas!';
  Timer? timer;
  @override
  void initState() {
    super.initState();
    const bancos = <_Carta>[
      _Carta('RÍO', 0, Icons.water),
      _Carta('AGUA', 0, Icons.water_drop),
      _Carta('PEZ', 1, Icons.set_meal),
      _Carta('ALETAS', 1, Icons.pets),
      _Carta('ÁRBOL', 2, Icons.park),
      _Carta('RAÍCES', 2, Icons.grass),
      _Carta('BASURA', 3, Icons.delete),
      _Carta('TACHO', 3, Icons.recycling),
      _Carta('RANA', 4, Icons.pest_control),
      _Carta('HUMEDAL', 4, Icons.waves),
      _Carta('PLANTA', 5, Icons.eco),
      _Carta('OXÍGENO', 5, Icons.air),
      _Carta('BOTELLA', 6, Icons.local_drink),
      _Carta('PLÁSTICO', 6, Icons.recycling),
      _Carta('GOTA', 7, Icons.water_drop),
      _Carta('CAUCE', 7, Icons.water),
      _Carta('AVE', 8, Icons.flutter_dash),
      _Carta('NIDO', 8, Icons.home),
      _Carta('LIMPIO', 9, Icons.clean_hands),
      _Carta('SIN BASURA', 9, Icons.waves),
      _Carta('BOSQUE', 10, Icons.forest),
      _Carta('SUELO', 10, Icons.landscape),
      _Carta('RECICLA', 11, Icons.recycling),
      _Carta('SEPARA', 11, Icons.category),
    ];
    final parejas = 2 + 2 * widget.nivel.clamp(1, 5);
    cartas = <_Carta>[for (final carta in bancos.take(parejas * 2)) carta]
      ..shuffle(math.Random());
    iniciarAvance(JuegoNivel.memoria, widget.nivel, (estado) {
      final orden = estado['orden'];
      final listas = estado['parejas'];
      if (orden is! List ||
          listas is! List ||
          orden.length != cartas.length ||
          orden.toSet().length != cartas.length) {
        return;
      }
      final banco = {for (final carta in cartas) carta.nombre: carta};
      if (!orden.every(banco.containsKey)) return;
      cartas.setAll(0, orden.map((id) => banco[id]!));
      for (final (i, carta) in cartas.indexed) {
        if (listas.contains(carta.pareja)) resueltas.add(i);
      }
      final n = estado['intentos'];
      if (n is int && n >= 0) intentos = n;
      if (resueltas.length == cartas.length) {
        mensaje = '¡Todas las parejas! Confirma el guardado.';
      }
    });
  }

  Future<void> destapar(int i) async {
    if (bloqueadas || resueltas.contains(i) || descubiertas.contains(i)) return;
    setState(() => descubiertas.add(i));
    if (primera == null) {
      primera = i;
      return;
    }
    final primero = primera!;
    primera = null;
    intentos++;
    if (cartas[primero].pareja == cartas[i].pareja) {
      setState(() {
        resueltas.add(primero);
        resueltas.add(i);
        mensaje =
            '¡Bien! ${cartas[primero].nombre} y ${cartas[i].nombre} forman pareja.';
      });
      guardarPaso({
        'orden': cartas.map((c) => c.nombre).toList(),
        'parejas': resueltas.map((j) => cartas[j].pareja).toSet().toList(),
        'intentos': intentos,
      });
      if (resueltas.length == cartas.length) {
        await _guardarRecompensa();
      }
      return;
    }
    setState(() {
      bloqueadas = true;
      mensaje = 'Mira bien las cartas...';
    });
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 1350), () {
      if (!mounted) return;
      setState(() {
        descubiertas.remove(primero);
        descubiertas.remove(i);
        bloqueadas = false;
        mensaje = '¡Sigue intentándolo!';
      });
    });
  }

  Future<void> _guardarRecompensa() async {
    if (guardando || guardado) return;
    setState(() => guardando = true);
    try {
      final resultado = await AppDependencies.jugadorController.completarNivel(
        JuegoNivel.memoria,
        widget.nivel,
      );
      if (mounted) {
        setState(() {
          guardado = true;
          mensaje = '¡Todas las parejas! ${resultado.mensajePremio}';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => mensaje =
              'No se guardó el progreso. Revisa Internet e inténtalo otra vez.',
        );
      }
    } finally {
      if (mounted) setState(() => guardando = false);
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => partida(
    iniciada: descubiertas.isNotEmpty || resueltas.isNotEmpty || intentos > 0,
    guardando: guardando,
    terminada: guardado,
    titulo: '¡Encuentra las parejas!',
    subtitulo: 'Une dos ideas relacionadas, como ÁRBOL y RAÍCES.',
    children: [
      Wrap(
        spacing: 10,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Text(
            '${resueltas.length ~/ 2} DE ${cartas.length ~/ 2} PAREJAS · NIVEL ${widget.nivel}',
            style: const TextStyle(
              color: AppColors.azulOscuro,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            '$intentos intentos',
            style: const TextStyle(
              color: AppColors.azulOscuro,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      TweenAnimationBuilder<double>(
        tween: Tween(end: resueltas.length / cartas.length),
        duration: const Duration(milliseconds: 380),
        builder: (context, v, child) => LinearProgressIndicator(
          value: v,
          backgroundColor: Colors.white,
          color: AppColors.naturaleza,
          minHeight: 12,
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      const SizedBox(height: 20),
      GridView.builder(
        itemCount: cartas.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: MediaQuery.sizeOf(context).width < 370 ? 3 : 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          mainAxisExtent: 100,
        ),
        itemBuilder: (context, i) => _CartaAnimada(
          key: ValueKey('carta_$i'),
          nombre: cartas[i].nombre,
          icono: cartas[i].icono,
          visible: descubiertas.contains(i) || resueltas.contains(i),
          resuelta: resueltas.contains(i),
          onTap: () => destapar(i),
        ),
      ),
      const SizedBox(height: 18),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: AlojarioCard(
          key: ValueKey(mensaje),
          color: AppColors.crema,
          child: Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.texto,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
      if (resueltas.length == cartas.length) ...[
        const SizedBox(height: 15),
        if (guardando) const Center(child: CircularProgressIndicator()),
        if (guardado)
          AccionesNivel(
            juego: JuegoNivel.memoria,
            nivel: widget.nivel,
            crear: (n) => MemoriaParejasPage(nivel: n),
          )
        else
          BotonAlojario(
            texto: guardando ? 'GUARDANDO…' : 'REINTENTAR GUARDADO',
            onPressed: guardando ? null : _guardarRecompensa,
          ),
      ],
    ],
  );
}

/// Giro tridimensional real con texto no espejado en la cara posterior.
class _CartaAnimada extends StatefulWidget {
  const _CartaAnimada({
    super.key,
    required this.nombre,
    required this.icono,
    required this.visible,
    required this.resuelta,
    required this.onTap,
  });
  final String nombre;
  final IconData icono;
  final bool visible, resuelta;
  final VoidCallback onTap;
  @override
  State<_CartaAnimada> createState() => _CartaAnimadaState();
}

class _CartaAnimadaState extends State<_CartaAnimada>
    with SingleTickerProviderStateMixin {
  late final AnimationController _giro;
  @override
  void initState() {
    super.initState();
    _giro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 510),
      value: widget.visible ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant _CartaAnimada anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.visible != widget.visible) {
      widget.visible ? _giro.forward() : _giro.reverse();
    }
  }

  @override
  void dispose() {
    _giro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    key: Key('memoria_${widget.nombre}'),
    onTap: widget.onTap,
    child: AnimatedBuilder(
      animation: _giro,
      builder: (context, child) {
        final t = Curves.easeInOut.transform(_giro.value);
        final atras = t > 0.5;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(math.pi * t),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(21),
              color: widget.resuelta
                  ? AppColors.naturaleza
                  : atras
                  ? AppColors.recompensa
                  : AppColors.juegos,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x18005683),
                  blurRadius: 9,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Center(
              child: atras
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                widget.resuelta
                                    ? Icons.check_circle
                                    : widget.icono,
                                color: AppColors.texto,
                                size: 34,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                widget.nombre,
                                style: const TextStyle(
                                  color: AppColors.texto,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : const Icon(
                      Icons.question_mark_rounded,
                      color: Colors.white,
                      size: 50,
                    ),
            ),
          ),
        );
      },
    ),
  );
}
