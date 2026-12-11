import '../repositories/jugador_repository.dart';
import '../entities/accesorio.dart';

enum ResultadoCompra { comprado, yaComprado, saldoInsuficiente, invalido }

/// Compra atómica en el repositorio local: valida saldo y unicidad.
class ComprarAccesorio {
  const ComprarAccesorio(this.repository);
  final JugadorRepository repository;

  ResultadoCompra call(String id) {
    final item = CatalogoAccesorios.porId(id);
    final jugador = repository.obtener();
    if (item == null || jugador == null) return ResultadoCompra.invalido;
    if (jugador.accesorios.contains(id)) return ResultadoCompra.yaComprado;
    if (jugador.gotitas < item.precio) return ResultadoCompra.saldoInsuficiente;
    repository.guardar(
      jugador.copyWith(
        gotitas: jugador.gotitas - item.precio,
        accesorios: [...jugador.accesorios, id],
        // La mochila no reemplaza el accesorio de cabeza.
        accesorioEquipado: id == 'mochila' ? null : id,
        accesorioEspalda: id == 'mochila' ? id : null,
      ),
    );
    return ResultadoCompra.comprado;
  }
}
