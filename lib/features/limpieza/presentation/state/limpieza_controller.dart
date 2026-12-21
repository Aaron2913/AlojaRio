import 'package:flutter/foundation.dart';
import '../../domain/entities/residuo.dart';
import '../../domain/usecases/recoger_residuo.dart';

class LimpiezaController extends ChangeNotifier {
  LimpiezaController({this.nivel = 0, required List<Residuo> disponibles}) {
    RangeError.checkValueInInterval(nivel, 0, _objetivos.length - 1, 'nivel');
    tablero = List.unmodifiable(
      disponibles.where((r) => r.esBasura).take(objetivo),
    );
  }
  static const _objetivos = [3, 6, 8, 12, 15, 18];
  late final List<Residuo> tablero;
  final int nivel;
  final Set<String> _recogidos = {};
  final _recoger = RecogerResiduo();
  int get objetivo => _objetivos[nivel];
  int get puntos => _recogidos.length;
  bool get terminado => puntos >= objetivo;
  bool recogido(String id) => _recogidos.contains(id);
  bool recoger(String id) {
    if (terminado) return false;
    // En la misión de tres objetos, "funda" identificaba al papel.
    final clave = nivel == 0 && id == 'funda' ? 'papel' : id;
    final residuo = tablero.where((r) => r.id == clave).firstOrNull;
    if (residuo == null) return false;
    final correcto = _recoger(residuo, _recogidos);
    if (correcto) notifyListeners();
    return correcto;
  }

  void reiniciar() {
    _recogidos.clear();
    notifyListeners();
  }
}
