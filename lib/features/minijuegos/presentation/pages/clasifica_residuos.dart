import 'package:alojario/features/minijuegos/presentation/widgets/partida.dart';
import 'package:alojario/features/jugador/presentation/state/mensaje_actividad.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/mascota_guia.dart';
import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';

class ClasificaResiduosPage extends StatefulWidget {
  const ClasificaResiduosPage({super.key, this.nivel = 1});
  final int nivel;
  @override
  State<ClasificaResiduosPage> createState() => _ClasificaResiduosPageState();
}

class _ClasificaResiduosPageState extends State<ClasificaResiduosPage>
    with PartidaConAvance<ClasificaResiduosPage> {
  static const todosObjetos = <(String, int, IconData)>[
    ('BOTELLA DE PLÁSTICO', 1, Icons.water_drop),
    ('HOJA DE CUADERNO', 0, Icons.description_outlined),
    ('CÁSCARA DE BANANA', 2, Icons.eco),
    ('ENVASE PLÁSTICO', 1, Icons.takeout_dining),
    ('PERIÓDICO', 0, Icons.newspaper),
    ('CORTEZA', 2, Icons.park),
    ('FRASCO DE PLÁSTICO', 1, Icons.inventory_2),
    ('CARTÓN', 0, Icons.inventory),
    ('HUESO DE FRUTA', 2, Icons.eco),
    ('VASO DE PLÁSTICO', 1, Icons.local_drink),
    ('SOBRE USADO', 0, Icons.mail),
    ('CÁSCARA DE NARANJA', 2, Icons.cleaning_services),
    ('BOLSA PLÁSTICA', 1, Icons.shopping_bag),
    ('TAPAS PLÁSTICAS', 1, Icons.circle),
    ('RESTOS DE VERDURA', 2, Icons.grass),
  ];
  late final List<(String, int, IconData)> objetos;
  static const colores = [
    Color(0xFF8EDEFF),
    Color(0xFFFFD978),
    Color(0xFF8EE2BA),
  ];
  int indice = 0;
  bool _resuelto = false;
  int? _destino;
  bool _volando = false, _guardando = false, _terminado = false;
  String _mensaje = '¡Toca el recipiente que corresponde!';

  @override
  void initState() {
    super.initState();
    final cantidad = [0, 6, 8, 10, 12, 15][widget.nivel.clamp(1, 5)];
    objetos = todosObjetos.take(cantidad).toList();
    iniciarAvance(JuegoNivel.clasificacion, widget.nivel, (estado) {
      final n = estado['clasificados'];
      if (n is int && n >= 0 && n <= objetos.length) {
        _resuelto = n == objetos.length;
        indice = _resuelto ? n - 1 : n;
      }
    });
  }

  Future<void> _elegir(int tipo) async {
    if (_volando || _guardando || _resuelto) return;
    if (objetos[indice].$2 != tipo) {
      setState(() => _mensaje = '¡Casi! Fíjate en el material del residuo.');
      return;
    }
    setState(() {
      _destino = tipo;
      _volando = true;
      _mensaje = '¡Buen trabajo! ♻️';
    });
    await Future<void>.delayed(const Duration(milliseconds: 720));
    if (!mounted) return;
    guardarPaso({'clasificados': indice + 1});
    if (indice == objetos.length - 1) {
      setState(() => _resuelto = true);
      await _guardar();
    } else {
      setState(() {
        indice++;
        _volando = false;
        _destino = null;
        _mensaje = '¡A por el siguiente residuo!';
      });
    }
  }

  Future<void> _guardar() async {
    if (_guardando || _terminado || !_resuelto) return;
    setState(() => _guardando = true);
    try {
      final resultado = await AppDependencies.jugadorController.completarNivel(
        JuegoNivel.clasificacion,
        widget.nivel,
      );
      if (!mounted) return;
      setState(() {
        _terminado = true;
        _mensaje = '¡El planeta te da las gracias! ${resultado.mensajePremio}';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _mensaje = 'No se pudo guardar. Revisa Internet y vuelve a intentar.';
        _volando = false;
        _destino = null;
      });
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) => partida(
    iniciada: indice > 0 || _volando || _resuelto,
    guardando: _guardando,
    terminada: _terminado,
    titulo: '¡Clasifica los residuos!',
    subtitulo: 'Toca el recipiente que corresponde a cada material.',
    children: [
      MascotaGuia(
        compacta: true,
        mensaje: _terminado
            ? '¡Eres experto en reciclaje!'
            : '¿Es papel, plástico u orgánico?',
      ),
      const SizedBox(height: 18),
      Text(
        '${indice + 1} DE ${objetos.length}',
        style: const TextStyle(
          color: AppColors.azulOscuro,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 7),
      TweenAnimationBuilder<double>(
        tween: Tween(end: _resuelto ? 1 : indice / objetos.length),
        duration: const Duration(milliseconds: 450),
        builder: (context, v, child) => LinearProgressIndicator(
          value: v,
          backgroundColor: Colors.white,
          color: AppColors.naturaleza,
          minHeight: 12,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      const SizedBox(height: 17),
      AlojarioCard(
        color: const Color(0xFFDCF6FF),
        child: Column(
          children: [
            const Text(
              '¿A DÓNDE VA ESTE OBJETO?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.texto,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 150,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 680),
                    curve: Curves.easeInOutCubic,
                    alignment: _volando && _destino != null
                        ? Alignment(
                            _destino == 0
                                ? -0.85
                                : _destino == 1
                                ? 0
                                : 0.85,
                            -1.3,
                          )
                        : Alignment.center,
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 680),
                      scale: _volando ? 0.45 : 1,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 680),
                        opacity: _volando ? 0.2 : 1,
                        child: Container(
                          key: ValueKey(indice),
                          width: 138,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x22005683),
                                blurRadius: 12,
                                offset: Offset(0, 7),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _terminado
                                    ? Icons.emoji_events
                                    : objetos[indice].$3,
                                size: 58,
                                color: AppColors.azulOscuro,
                              ),
                              const SizedBox(height: 5),
                              Text(
                                _terminado
                                    ? '¡COMPLETADO!'
                                    : objetos[indice].$1,
                                maxLines: 2,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.texto,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_volando)
                    const Align(
                      alignment: Alignment.bottomCenter,
                      child: Text('✨ ♻️ ✨', style: TextStyle(fontSize: 26)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '¡Elige el tacho correcto!',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.texto,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Row(
        children: [
          _tacho('PAPEL', Icons.description_outlined, colores[0], 0),
          const SizedBox(width: 9),
          _tacho('PLÁSTICO', Icons.recycling_rounded, colores[1], 1),
          const SizedBox(width: 9),
          _tacho('ORGÁNICO', Icons.spa_rounded, colores[2], 2),
        ],
      ),
      const SizedBox(height: 18),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        child: AlojarioCard(
          key: ValueKey(_mensaje),
          color: AppColors.crema,
          child: Text(
            _mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.texto,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
      if (_terminado) ...[
        const SizedBox(height: 17),
        AccionesNivel(
          juego: JuegoNivel.clasificacion,
          nivel: widget.nivel,
          crear: (n) => ClasificaResiduosPage(nivel: n),
        ),
      ] else if (_resuelto && !_guardando) ...[
        BotonAlojario(texto: 'REINTENTAR GUARDADO', onPressed: _guardar),
      ] else if (_guardando) ...[
        const SizedBox(height: 10),
        const Center(child: CircularProgressIndicator()),
      ],
    ],
  );

  Widget _tacho(String titulo, IconData icono, Color color, int tipo) =>
      Expanded(
        child: AnimatedScale(
          scale: _destino == tipo && _volando ? 1.12 : 1,
          duration: const Duration(milliseconds: 300),
          child: Material(
            color: color,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              key: Key('recipiente_$tipo'),
              onTap: _volando || _guardando || _resuelto
                  ? null
                  : () => _elegir(tipo),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 2,
                ),
                child: Column(
                  children: [
                    Icon(icono, color: AppColors.texto, size: 26),
                    const Icon(
                      Icons.delete_rounded,
                      color: AppColors.texto,
                      size: 54,
                    ),
                    FittedBox(
                      child: Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: AppColors.texto,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
