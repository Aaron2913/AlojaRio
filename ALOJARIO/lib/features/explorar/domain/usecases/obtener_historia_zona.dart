import '../entities/historia_zona.dart';
import '../repositories/historia_zona_repository.dart';

class ObtenerHistoriaZona {
  const ObtenerHistoriaZona(this.repository);
  final HistoriaZonaRepository repository;

  HistoriaZona call(int id) => repository.obtener(id);
}
