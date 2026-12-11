import '../entities/barrio.dart';

abstract class BarrioRepository {
  List<Barrio> porZona(int zonaId);
  Barrio obtener(String id);
}
