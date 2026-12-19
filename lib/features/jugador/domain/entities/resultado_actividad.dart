/// Confirmación de esta partida. Una actividad nueva puede no otorgar gotitas.
class ResultadoActividad {
  const ResultadoActividad({
    required this.nueva,
    required this.premio,
    required this.yaCobrada,
  });
  final bool nueva;
  final int premio;
  final bool yaCobrada;
}
