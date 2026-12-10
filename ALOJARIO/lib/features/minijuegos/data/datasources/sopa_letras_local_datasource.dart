import '../../domain/entities/palabra_oculta.dart';

/// El contenido educativo está en data, no incrustado en los botones.
abstract final class SopaLetrasLocalDataSource {
  static const filas = ['AGUAP', 'LOJAE', 'RIOTM', 'SOLER', 'TUGAA'];
  static const objetivos = <PalabraOculta>[
    PalabraOculta('AGUA', [0, 1, 2, 3]),
    PalabraOculta('LOJA', [5, 6, 7, 8]),
    PalabraOculta('RÍO', [10, 11, 12]),
    PalabraOculta('SOL', [15, 16, 17]),
    PalabraOculta('TUGA', [20, 21, 22, 23]),
  ];
}
