import '../entities/jugador.dart';
import '../entities/accesorio.dart';

enum ResultadoCompra {
  comprado,
  yaComprado,
  saldoInsuficiente,
  precioCambiado,
  invalido,
}

/// Reglas locales de compra. La escritura se confirma en el repositorio.
abstract final class ComprarAccesorio {
  static (ResultadoCompra, Jugador?) evaluar(Jugador? jugador, String id) {
    final item = CatalogoAccesorios.porId(id);
    if (item == null || jugador == null) {
      return (ResultadoCompra.invalido, null);
    }
    if (jugador.accesorios.contains(id)) {
      return (ResultadoCompra.yaComprado, null);
    }
    if (jugador.gotitas < item.precio) {
      return (ResultadoCompra.saldoInsuficiente, null);
    }
    return (
      ResultadoCompra.comprado,
      equipar(
        jugador.copyWith(
          gotitas: jugador.gotitas - item.precio,
          preciosPagados: {...jugador.preciosPagados, id: item.precio},
          accesorios: [...jugador.accesorios, id],
        ),
        id,
      ),
    );
  }

  static Jugador equipar(Jugador jugador, String id) => id == 'mochila'
      ? jugador.copyWith(accesorioEspalda: id)
      : jugador.copyWith(accesorioEquipado: id);
}
