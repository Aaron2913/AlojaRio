import 'data/repositories/historia_zona_repository_local.dart';
import 'domain/usecases/obtener_historia_zona.dart';

/// Conexión de dependencias SOLO del módulo Explorar.
/// No toca la configuración actual de Supabase.
abstract final class ExplorarDependencies {
  static const obtenerHistoria = ObtenerHistoriaZona(
    HistoriaZonaRepositoryLocal(),
  );
}
