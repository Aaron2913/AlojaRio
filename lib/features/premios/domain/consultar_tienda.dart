import 'package:alojario/features/jugador/domain/entities/accesorio.dart';
import 'package:alojario/features/jugador/domain/entities/jugador.dart';

enum VistaTienda { todos, comprables, propios }

enum OrdenTienda { catalogo, menorPrecio, mayorPrecio }

/// Una oferta depende del saldo gastable y del precio publicado hoy.
/// Al confirmar, el repositorio vuelve a verificar el precio y la propiedad.
List<Accesorio> consultarTienda(
  List<Accesorio> catalogo,
  Jugador? jugador, {
  required VistaTienda vista,
  required OrdenTienda orden,
}) {
  final visibles = catalogo.where((item) {
    final propio = jugador?.accesorios.contains(item.id) ?? false;
    return switch (vista) {
      VistaTienda.todos => true,
      VistaTienda.propios => propio,
      VistaTienda.comprables =>
        jugador != null && !propio && jugador.gotitas >= item.precio,
    };
  }).toList();
  if (orden != OrdenTienda.catalogo) {
    visibles.sort((a, b) {
      final precio = orden == OrdenTienda.menorPrecio
          ? a.precio.compareTo(b.precio)
          : b.precio.compareTo(a.precio);
      return precio != 0 ? precio : a.id.compareTo(b.id);
    });
  }
  return visibles;
}
