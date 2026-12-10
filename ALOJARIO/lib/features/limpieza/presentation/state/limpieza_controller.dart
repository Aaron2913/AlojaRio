import 'package:flutter/foundation.dart';
import '../../domain/entities/residuo.dart';
import '../../domain/usecases/recoger_residuo.dart';

class LimpiezaController extends ChangeNotifier {
  final Set<String> _recogidos = {};
  final _recoger = RecogerResiduo();
  static const residuos = [
    Residuo('botella', 'Botella de plástico', esBasura: true),
    Residuo('papel', 'Papel', esBasura: true),
    Residuo('lata', 'Lata de aluminio', esBasura: true),
    Residuo('flor', 'Flor', esBasura: false),
    Residuo('animal', 'Animal', esBasura: false),
  ];
  int get puntos => _recogidos.length;
  bool get terminado => puntos == 3;
  bool recogido(String id) => _recogidos.contains(id);
  bool recoger(String id) {
    final clave = id == 'funda' ? 'papel' : id;
    final residuo = residuos.firstWhere((e) => e.id == clave);
    final correcto = _recoger(residuo, _recogidos);
    if (correcto) notifyListeners();
    return correcto;
  }
  void reiniciar() { _recogidos.clear(); notifyListeners(); }
}
