import '../entities/residuo.dart';

/// Devuelve true solo si es basura y aún no se había recogido.
class RecogerResiduo {
  bool call(Residuo residuo, Set<String> recogidos) {
    if (!residuo.esBasura || recogidos.contains(residuo.id)) return false;
    recogidos.add(residuo.id);
    return true;
  }
}
