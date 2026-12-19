import 'data/repositories/barrio_repository_local.dart';
import 'domain/usecases/obtener_barrios.dart';

abstract final class BarrioDependencies {
  static const obtener = ObtenerBarrios(BarrioRepositoryLocal());
}
