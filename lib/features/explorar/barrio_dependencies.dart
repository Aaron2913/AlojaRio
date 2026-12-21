import 'package:alojario/core/di/app_dependencies.dart';
import 'data/repositories/barrio_repository_local.dart';
import 'domain/usecases/obtener_barrios.dart';

abstract final class BarrioDependencies {
  static ObtenerBarrios get obtener =>
      ObtenerBarrios(BarrioRepositoryLocal(AppDependencies.catalogo.barrios));
}
