import 'package:alojario/core/error/app_exception.dart';
import 'package:flutter/material.dart';
import '../../domain/consultar_tienda.dart';
import 'package:alojario/core/widgets/estado_contenido.dart';
import 'package:alojario/core/di/app_dependencies.dart';
import 'package:alojario/core/theme/app_colors.dart';
import 'package:alojario/core/widgets/figma_page.dart';
import 'package:alojario/core/widgets/personaje_estilo.dart';
import 'package:alojario/features/jugador/domain/entities/accesorio.dart';
import 'package:alojario/features/jugador/domain/usecases/comprar_accesorio.dart';

/// La compra confirma el precio de la oferta mostrada.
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
  static const colores = <String, Color>{
    'sombrero': Color(0xFFFFE49B),
    'gorro': Color(0xFFBDEFFB),
    'corona': Color(0xFFCFBEFF),
    'mochila': Color(0xFF97E5D9),
  };
  VistaTienda _vista = VistaTienda.todos;
  OrdenTienda _orden = OrdenTienda.catalogo;

  bool _comprando = false;
  Object? _errorCatalogo;

  Future<void> _actualizar() async {
    if (_comprando) return;
    setState(() => _comprando = true);
    try {
      await AppDependencies.jugadorController.recargar();
      _errorCatalogo = null;
    } catch (e) {
      _errorCatalogo = e;
    } finally {
      if (mounted) setState(() => _comprando = false);
    }
  }

  Future<void> _seleccionar(Accesorio a) async {
    if (_comprando || ModalRoute.of(context)?.isCurrent != true) return;
    final controller = AppDependencies.jugadorController;
    if (controller.accesorios.contains(a.id)) {
      final quitar =
          controller.accesorioEquipado == a.id ||
          controller.accesorioEspalda == a.id;
      setState(() => _comprando = true);
      try {
        final resultado = quitar
            ? await controller.quitar(a.id)
            : await controller.equipar(a.id);
        if (mounted) {
          avisoAlojario(
            context,
            !resultado
                ? 'No se pudo cambiar el estilo. Actualiza la tienda.'
                : quitar
                ? 'Quitaste ${a.nombre}. Sigue en tu inventario.'
                : '¡${a.nombre} equipado!',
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
        scrollable: true,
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
      final resultado = await controller.comprar(a.id, precio: a.precio);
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
        case ResultadoCompra.precioCambiado:
          avisoAlojario(
            context,
            'El precio cambió. Revisa el nuevo valor antes de canjear.',
          );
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
    final visibles = consultarTienda(
      c.catalogo.accesorios,
      c.jugador,
      vista: _vista,
      orden: _orden,
    );
    return AlojarioPage(
      guardando: _comprando,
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
              Expanded(
                child: Column(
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
                ancho: MediaQuery.sizeOf(context).width < 400 ? 76 : 125,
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
                      'Toca un accesorio para equiparlo o quitarlo. Los cambios se guardan al instante.',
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
        if (_errorCatalogo != null)
          EstadoContenido.fallo(
            _errorCatalogo,
            'No pudimos actualizar la tienda.',
          ),
        TextButton.icon(
          onPressed: _comprando ? null : _actualizar,
          icon: const Icon(Icons.refresh),
          label: Text(
            _errorCatalogo == null ? 'Actualizar tienda' : 'Reintentar',
          ),
        ),

        if (_errorCatalogo == null && c.catalogo.accesorios.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            children: [
              for (final tipo in VistaTienda.values)
                ChoiceChip(
                  key: Key('tienda_${tipo.name}'),
                  label: Text(switch (tipo) {
                    VistaTienda.todos => 'Todos',
                    VistaTienda.comprables => 'Puedo comprar',
                    VistaTienda.propios => 'Mis accesorios',
                  }),
                  selected: _vista == tipo,
                  onSelected: _comprando
                      ? null
                      : (activo) => setState(
                          () => _vista = activo ? tipo : VistaTienda.todos,
                        ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          DropdownButton<OrdenTienda>(
            key: const Key('orden_tienda'),
            isExpanded: true,
            itemHeight: null,
            value: _orden,
            items: const [
              DropdownMenuItem(
                value: OrdenTienda.catalogo,
                child: Text('Orden del catálogo'),
              ),
              DropdownMenuItem(
                value: OrdenTienda.menorPrecio,
                child: Text('Menor precio primero'),
              ),
              DropdownMenuItem(
                value: OrdenTienda.mayorPrecio,
                child: Text('Mayor precio primero'),
              ),
            ],
            onChanged: _comprando
                ? null
                : (orden) {
                    if (orden != null) setState(() => _orden = orden);
                  },
          ),
          if (_vista != VistaTienda.todos || _orden != OrdenTienda.catalogo)
            TextButton.icon(
              onPressed: _comprando
                  ? null
                  : () => setState(() {
                      _vista = VistaTienda.todos;
                      _orden = OrdenTienda.catalogo;
                    }),
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Limpiar filtros'),
            ),
          const SizedBox(height: 14),
        ],
        if (_errorCatalogo == null && c.catalogo.accesorios.isEmpty)
          const EstadoContenido(
            EstadoVista.vacio,
            'No hay accesorios disponibles.',
          )
        else if (_errorCatalogo == null && visibles.isEmpty)
          EstadoContenido(
            EstadoVista.vacio,
            _vista == VistaTienda.propios
                ? 'Aún no tienes accesorios.'
                : 'No hay accesorios nuevos que puedas comprar con tu saldo.',
          )
        else if (_errorCatalogo == null)
          CuadriculaAdaptable(
            children: List.generate(visibles.length, (index) {
              final a = visibles[index];
              final comprado = c.accesorios.contains(a.id);
              final pagado = c.jugador?.preciosPagados[a.id];
              final equipado = a.id == 'mochila'
                  ? c.accesorioEspalda == 'mochila' ||
                        c.accesorioEquipado == 'mochila'
                  : c.accesorioEquipado == a.id;
              final tarjeta = AnimatedScale(
                key: ValueKey(a.id),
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
                        backgroundColor: colores[a.id],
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
                              ? '✓ QUITAR'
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
              if (pagado == null) return tarjeta;
              return Tooltip(
                message: 'Pagaste $pagado gotitas',
                child: tarjeta,
              );
            }),
          ),
        const SizedBox(height: 19),
        BotonAlojario(
          texto: 'LISTO',
          icono: Icons.check_circle,
          onPressed: _comprando ? null : () => Navigator.maybePop(context),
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
