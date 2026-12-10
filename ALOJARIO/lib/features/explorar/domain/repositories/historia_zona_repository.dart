import '../entities/historia_zona.dart';

/// Contrato para obtener contenido educativo sin indicar su origen.
abstract class HistoriaZonaRepository {
  HistoriaZona obtener(int id);
}
