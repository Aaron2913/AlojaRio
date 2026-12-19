import 'package:alojario/core/error/app_exception.dart';
import 'package:flutter/material.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/personaje_estilo.dart';
import 'package:alojario/features/jugador/domain/entities/accesorio.dart';
import 'package:alojario/features/jugador/domain/usecases/comprar_accesorio.dart';

/// Frame 29. Los precios no son mock: la compra modifica el saldo persistido.
class TiendaGotitasPage extends StatefulWidget {
  const TiendaGotitasPage({super.key});
  @override
  State<TiendaGotitasPage> createState() => _TiendaGotitasPageState();
}

class _TiendaGotitasPageState extends State<TiendaGotitasPage> {
  // Imágenes propias y reconocibles: sombrero, gorro, corona y mochila.
  // No se requiere instalar paquetes de iconos externos.
  static const imagenes = <String, String>{
    'sombrero': 'assets/imagenes/tienda_sombrero.png',
    'gorro': 'assets/imagenes/tienda_gorro.png',
    'corona': 'assets/imagenes/tienda_corona.png',
    'mochila': 'assets/imagenes/tienda_mochila.png',
  };
  static const colores = <Color>[
    Color(0xFFFFE49B),
    Color(0xFFBDEFFB),
    Color(0xFFCFBEFF),
    Color(0xFF97E5D9),
  ];
  bool _comprando = false;
  Future<void> _seleccionar(Accesorio a) async {
    if (_comprando) return;
    final controller = AppDependencies.jugadorController;
    if (controller.accesorios.contains(a.id)) {
      setState(() => _comprando = true);
      try {
        final resultado = await controller.equipar(a.id);
        if (mounted) {
          avisoAlojario(
            context,
            resultado ? '¡${a.nombre} equipado!' : 'No se pudo equipar.',
          );
        }
      } catch (e) {
        if (mounted) {
          avisoAlojario(
            context,
            AppException.mensaje(e, 'No se pudo guardar el accesorio.'),
          );
        }
      } finally {
        if (mounted) setState(() => _comprando = false);
      }
      return;
    }
    if (controller.gotitas < a.precio) {
      avisoAlojario(
        context,
        'Necesitas ${a.precio - controller.gotitas} gotitas más para ${a.nombre}. ¡Completa misiones!',
      );
      return;
    }
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('¿Comprar ${a.nombre}?'),
        content: Text(
          'Cuesta ${a.precio} gotitas. Ahora tienes ${controller.gotitas}. ¿Quieres canjearlas?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Canjear'),
          ),
        ],
      ),
    );
    if (!mounted || confirmar != true) return;
    setState(() => _comprando = true);
    try {
      final resultado = await controller.comprar(a.id);
      if (!mounted) return;
      switch (resultado) {
        case ResultadoCompra.comprado:
          avisoAlojario(
            context,
            '¡Compraste ${a.nombre}! Se descontaron ${a.precio} gotitas.',
          );
        case ResultadoCompra.yaComprado:
          final equipado = await controller.equipar(a.id);
          if (mounted) {
            avisoAlojario(
              context,
              equipado
                  ? 'Ya tienes este accesorio. ¡Equipado!'
                  : 'Ya lo tienes, pero falta equiparlo.',
            );
          }
        case ResultadoCompra.saldoInsuficiente:
          avisoAlojario(context, 'Saldo insuficiente.');
        case ResultadoCompra.invalido:
          avisoAlojario(context, 'No fue posible completar la compra.');
      }
    } catch (e) {
      if (mounted) {
        avisoAlojario(
          context,
          AppException.mensaje(
            e,
            'No se pudo confirmar la compra. Revisa tu saldo.',
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _comprando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppDependencies.jugadorController;
    final saldo = c.gotitas;
    return AlojarioPage(
      pestanaActiva: 3,
      key: const Key('pantalla_29_tienda'),
      titulo: 'Tienda de gotitas',
      subtitulo: '¡Personaliza tu aventura!',
      colorFondo: AppColors.crema,
      children: [
        AlojarioCard(
          color: AppColors.azulOscuro,
          padding: const EdgeInsets.all(19),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 31,
                backgroundColor: AppColors.fondo,
                child: Icon(
                  Icons.water_drop_outlined,
                  size: 35,
                  color: AppColors.azulOscuro,
                ),
              ),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'TUS GOTITAS',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$saldo 💧',
                    key: const Key('saldo_tienda'),
                    style: const TextStyle(
                      color: AppColors.recompensa,
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (_comprando) ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(color: AppColors.naturaleza),
        ],
        const SizedBox(height: 18),
        AlojarioCard(
          color: const Color(0xFFECFAFF),
          child: Row(
            children: [
              PersonajeEstilo(
                personaje: c.jugador?.personaje ?? 'Goti',
                ancho: 125,
                alto: 142,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¡PRUÉBATE TU ESTILO!',
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.texto,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Combina un accesorio de cabeza y una mochila.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.azulOscuro,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${c.accesorios.length} accesorios en tu inventario',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.azulOscuro,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'ELIGE UN ACCESORIO',
          style: TextStyle(
            color: AppColors.texto,
            fontSize: 19,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 13),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: CatalogoAccesorios.accesorios.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 11,
            mainAxisSpacing: 11,
            childAspectRatio: 0.88,
          ),
          itemBuilder: (context, index) {
            final a = CatalogoAccesorios.accesorios[index];
            final comprado = c.accesorios.contains(a.id);
            final equipado = a.id == 'mochila'
                ? c.accesorioEspalda == 'mochila' ||
                      c.accesorioEquipado == 'mochila'
                : c.accesorioEquipado == a.id;
            return AnimatedScale(
              scale: equipado ? 1.035 : 1,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutBack,
              child: AlojarioCard(
                onTap: _comprando ? null : () => _seleccionar(a),
                padding: const EdgeInsets.all(8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: colores[index],
                      child: Image.asset(
                        imagenes[a.id]!,
                        key: Key('icono_tienda_${a.id}'),
                        width: 75,
                        height: 75,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      a.nombre,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: const TextStyle(
                        color: AppColors.texto,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.fondo,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        equipado
                            ? '✓ EQUIPADO'
                            : comprado
                            ? 'EQUIPAR'
                            : '💧 ${a.precio}',
                        style: const TextStyle(
                          color: AppColors.azulOscuro,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 19),
        BotonAlojario(
          texto: '¡GUARDAR MI ESTILO!',
          icono: Icons.check_circle,
          onPressed: () {
            final cabeza = c.nombreAccesorio;
            final mochila =
                c.accesorioEspalda == 'mochila' ||
                c.accesorioEquipado == 'mochila';
            avisoAlojario(
              context,
              cabeza == null && !mochila
                  ? 'Toca un accesorio para comprarlo y equiparlo.'
                  : '¡Tu estilo está guardado en tu perfil!'
                        '${cabeza == null ? '' : ' $cabeza.'}'
                        '${mochila ? ' Mochila.' : ''}',
            );
          },
        ),
        const SizedBox(height: 10),
        const Text(
          'Las compras se hacen solo con gotitas del juego. No se usa dinero real.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: AppColors.azulOscuro),
        ),
      ],
    );
  }
}
