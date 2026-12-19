enum RetoSector {
  descubre('reto_descubre', 30),
  recoge('reto_recoge', 30),
  album('reto_album', 30),
  ayuda('reto_ayuda', 0),
  mision('mision_zona_sur', 40);

  const RetoSector(this.id, this.premio);
  final String id;
  final int premio;

  static const requisitos = [descubre, recoge, album, ayuda];
}
