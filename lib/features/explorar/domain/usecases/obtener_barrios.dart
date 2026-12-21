import '../entities/barrio.dart';
import '../repositories/barrio_repository.dart';

class ObtenerBarrios {
  const ObtenerBarrios(this._repository);
  final BarrioRepository _repository;
  List<Barrio> porZona(int zonaId) => _repository.porZona(zonaId);
  Barrio obtener(String id) => _repository.obtener(id);
}
