import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';

/// Frame 09: revela cuatro elementos del río.
class DescubreElementosPage extends StatefulWidget {
  const DescubreElementosPage({super.key});
  @override
  State<DescubreElementosPage> createState() => _DescubreElementosPageState();
}

class _DescubreElementosPageState extends State<DescubreElementosPage> {
  final Set<String> encontrados = {};
  static const objetos = <(String, IconData)>[
    ('ÁRBOL', Icons.park_outlined),
    ('PUENTE', Icons.architecture),
    ('RÍO', Icons.water),
    ('ANIMALES', Icons.pets),
  ];
  void tocar(String id) {
    if (encontrados.contains(id)) return;
    setState(() => encontrados.add(id));
    if (encontrados.length == objetos.length) {
      AppDependencies.jugadorController
          .completarReto('reto_descubre', premio: 30)
          .catchError((Object error) {
            if (mounted)
              avisoAlojario(
                context,
                'No se guardó el avance. Revisa tu conexión.',
              );
            return false;
          });
    }
  }

  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: '¡Toca y descubre!',
    subtitulo: 'Hay secretos escondidos en el río',
    children: [
      const Text(
        'RETO 1 DE 4',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: AppColors.azulOscuro,
        ),
      ),
      const SizedBox(height: 15),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 1.15,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          for (final objeto in objetos)
            AlojarioCard(
              onTap: () => tocar(objeto.$1),
              color: encontrados.contains(objeto.$1)
                  ? AppColors.naturaleza
                  : Colors.white,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(objeto.$2, size: 60, color: AppColors.texto),
                  const SizedBox(height: 11),
                  Text(
                    objeto.$1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.texto,
                    ),
                  ),
                  if (encontrados.contains(objeto.$1))
                    const Icon(Icons.check_circle, color: AppColors.azulOscuro),
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: 17),
      Text(
        '¡${encontrados.length} DE 4! ${encontrados.length == 4 ? '¡Bien hecho!' : '¡Encuentra el último secreto!'}',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 18,
          color: AppColors.azulOscuro,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 15),
      if (encontrados.length == 4)
        BotonAlojario(
          texto: 'SIGUIENTE RETO',
          onPressed: () => abrirPagina(context, const RecogeYLimpiaPage()),
        ),
    ],
  );
}

/// Frame 10: recoge residuos visualmente, sin tocar la naturaleza.
class RecogeYLimpiaPage extends StatefulWidget {
  const RecogeYLimpiaPage({super.key});
  @override
  State<RecogeYLimpiaPage> createState() => _RecogeYLimpiaPageState();
}

class _RecogeYLimpiaPageState extends State<RecogeYLimpiaPage> {
  final Set<String> recogidos = {};
  static const objetos = <(String, IconData)>[
    ('BOTELLA', Icons.water_drop),
    ('ENVASE', Icons.takeout_dining_outlined),
    ('BOLSA', Icons.shopping_bag_outlined),
  ];
  void recoger(String id) {
    if (recogidos.contains(id)) return;
    setState(() => recogidos.add(id));
    if (recogidos.length == objetos.length) {
      AppDependencies.jugadorController
          .completarReto('reto_recoge', premio: 30)
          .catchError((Object error) {
            if (mounted)
              avisoAlojario(
                context,
                'No se guardó el avance. Revisa tu conexión.',
              );
            return false;
          });
    }
  }

  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: '¡Rescata el río!',
    subtitulo: '¡Recoge la basura antes de que llegue al agua!',
    children: [
      const Text(
        'RETO 2 DE 4',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: AppColors.azulOscuro,
        ),
      ),
      const SizedBox(height: 18),
      AlojarioCard(
        color: const Color(0xFFA0E6F7),
        child: Column(
          children: [
            const Icon(Icons.water, size: 95, color: AppColors.azulOscuro),
            const Text(
              '¡Toca cada residuo!',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: AppColors.texto,
              ),
            ),
            const SizedBox(height: 12),
            for (final item in objetos)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AlojarioCard(
                  color: recogidos.contains(item.$1)
                      ? AppColors.naturaleza
                      : Colors.white,
                  onTap: () => recoger(item.$1),
                  child: Row(
                    children: [
                      Icon(item.$2, color: AppColors.texto, size: 29),
                      const SizedBox(width: 11),
                      Text(
                        item.$1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          color: AppColors.texto,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        recogidos.contains(item.$1)
                            ? Icons.check_circle
                            : Icons.touch_app,
                        color: AppColors.azulOscuro,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      Text(
        '♻ ENCONTRADOS: ${recogidos.length} / 3',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w900,
          color: AppColors.azulOscuro,
        ),
      ),
      const SizedBox(height: 15),
      if (recogidos.length == 3)
        BotonAlojario(
          texto: '¡CADA RESIDUO FUERA DEL RÍO CUENTA!',
          onPressed: () => abrirPagina(context, const AlbumNaturalezaPage()),
        ),
    ],
  );
}

/// Frame 12: álbum coleccionable, incluyendo Nutria por descubrir.
class AlbumNaturalezaPage extends StatefulWidget {
  const AlbumNaturalezaPage({super.key});
  @override
  State<AlbumNaturalezaPage> createState() => _AlbumNaturalezaPageState();
}

class _AlbumNaturalezaPageState extends State<AlbumNaturalezaPage> {
  final Set<String> vistos = {};
  static const criaturas = <(String, IconData, Color)>[
    ('Colibrí', Icons.flutter_dash, Color(0xFFD8C5FF)),
    ('Sauce', Icons.park, Color(0xFFBFF1D6)),
    ('Trucha', Icons.set_meal_outlined, Color(0xFFBCEFFD)),
    ('Nutria', Icons.pets, Color(0xFFFFE7BB)),
  ];
  void descubrir(String id) {
    if (vistos.contains(id)) return;
    setState(() => vistos.add(id));
    if (vistos.length == criaturas.length) {
      AppDependencies.jugadorController
          .completarReto('reto_album', premio: 30)
          .catchError((Object error) {
            if (mounted)
              avisoAlojario(
                context,
                'No se guardó el avance. Revisa tu conexión.',
              );
            return false;
          });
    }
  }

  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: 'Álbum natural',
    subtitulo: '¡Descubre a los amigos del río!',
    children: [
      const Text(
        'RETO 3 DE 4',
        style: TextStyle(
          color: AppColors.azulOscuro,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 15),
      GridView.count(
        crossAxisCount: 2,
        childAspectRatio: 0.93,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        children: [
          for (final c in criaturas)
            AlojarioCard(
              onTap: () => descubrir(c.$1),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 39,
                    backgroundColor: c.$3,
                    child: Icon(c.$2, color: AppColors.texto, size: 46),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    c.$1,
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppColors.texto,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    vistos.contains(c.$1) ? '✓ DESCUBIERTO' : 'POR DESCUBRIR',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.azulOscuro,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      const SizedBox(height: 18),
      const Text(
        'Cada criatura tiene un superpoder en su ecosistema.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.texto, fontWeight: FontWeight.w800),
      ),
      if (vistos.length == criaturas.length) ...[
        const SizedBox(height: 18),
        BotonAlojario(
          texto: '¡ÚLTIMO RETO!',
          onPressed: () => abrirPagina(context, const ComoAyudarPage()),
        ),
      ],
    ],
  );
}

/// Frame 11: elección con retroalimentación inmediata.
class ComoAyudarPage extends StatefulWidget {
  const ComoAyudarPage({super.key});
  @override
  State<ComoAyudarPage> createState() => _ComoAyudarPageState();
}

class _ComoAyudarPageState extends State<ComoAyudarPage> {
  int? respuesta;
  @override
  Widget build(BuildContext context) => AlojarioPage(
    titulo: '¿Qué harías tú?',
    subtitulo: '¡Un guardián toma buenas decisiones!',
    children: [
      const Text(
        'RETO 4 DE 4',
        style: TextStyle(
          color: AppColors.azulOscuro,
          fontWeight: FontWeight.w900,
        ),
      ),
      const SizedBox(height: 17),
      const AlojarioCard(
        color: AppColors.crema,
        child: Column(
          children: [
            Icon(Icons.recycling, color: AppColors.azulOscuro, size: 85),
            Text(
              '¡Encontraste una botella!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                color: AppColors.texto,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              '¿Qué hacemos con ella?',
              style: TextStyle(fontSize: 17, color: AppColors.azulOscuro),
            ),
          ],
        ),
      ),
      const SizedBox(height: 19),
      for (final item in const <(String, String, int)>[
        ('A', '¡Al tacho de reciclaje!', 0),
        ('B', 'La dejo en el suelo', 1),
        ('C', 'La lanzo al río', 2),
      ])
        TarjetaAccion(
          titulo: '${item.$1}  ${item.$2}',
          descripcion: respuesta == item.$3
              ? (respuesta == 0
                    ? '¡Correcto, cuidas el río!'
                    : '¡Intenta de nuevo!')
              : 'Toca para responder',
          icono: respuesta == item.$3
              ? (respuesta == 0 ? Icons.check_circle : Icons.close)
              : Icons.radio_button_unchecked,
          color: respuesta == item.$3 && respuesta == 0
              ? AppColors.naturaleza
              : AppColors.fondo,
          onTap: () {
            setState(() => respuesta = item.$3);
            if (item.$3 == 0) {
              AppDependencies.jugadorController
                  .completarReto('reto_ayuda')
                  .catchError((Object error) {
                    if (mounted)
                      avisoAlojario(
                        context,
                        'No se guardó el avance. Revisa tu conexión.',
                      );
                    return false;
                  });
            }
          },
        ),
      if (respuesta == 0) ...[
        const SizedBox(height: 12),
        BotonAlojario(
          texto: '¡VER MI MISIÓN!',
          onPressed: () => abrirPagina(context, const MisionCumplidaPage()),
        ),
      ],
    ],
  );
}

/// Frame 13: premio final de la Zona Sur (+40 una sola vez).
class MisionCumplidaPage extends StatefulWidget {
  const MisionCumplidaPage({super.key});
  @override
  State<MisionCumplidaPage> createState() => _MisionCumplidaPageState();
}

class _MisionCumplidaPageState extends State<MisionCumplidaPage> {
  bool? ganadas;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final control = AppDependencies.jugadorController;
      const claves = [
        'reto_descubre',
        'reto_recoge',
        'reto_album',
        'reto_ayuda',
      ];
      final completada = claves.every(control.completo);
      bool premio = false;
      try {
        if (completada) {
          premio = await control.completarReto('mision_zona_sur', premio: 40);
        }
      } catch (e) {
        if (mounted)
          avisoAlojario(context, 'No se pudo guardar la misión en la nube.');
      }
      if (mounted) setState(() => ganadas = premio);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = AppDependencies.jugadorController;
    final completada = const [
      'reto_descubre',
      'reto_recoge',
      'reto_album',
      'reto_ayuda',
    ].every(c.completo);
    return AlojarioPage(
      titulo: completada ? '¡MISIÓN CUMPLIDA!' : '¡SIGUE EXPLORANDO!',
      subtitulo: completada
          ? '¡El río está más feliz gracias a ti!'
          : 'Completa los 4 retos del sector para ganar el premio.',
      children: [
        const SizedBox(height: 20),
        Center(child: Image.asset('assets/imagenes/goti.png', height: 215)),
        const SizedBox(height: 25),
        AlojarioCard(
          color: AppColors.recompensa,
          child: Column(
            children: [
              Icon(
                completada ? Icons.emoji_events : Icons.lock_outline,
                color: AppColors.texto,
                size: 67,
              ),
              const SizedBox(height: 10),
              Text(
                completada
                    ? (ganadas == true ? '+40 GOTITAS' : 'MISIÓN YA PREMIADA')
                    : 'RETO INCOMPLETO',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.texto,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        BotonAlojario(
          texto: 'VOLVER AL MAPA',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
