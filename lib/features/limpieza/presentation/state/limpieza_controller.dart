import 'package:flutter/foundation.dart';
import '../../domain/entities/residuo.dart';
import '../../domain/usecases/recoger_residuo.dart';

class LimpiezaController extends ChangeNotifier {
  LimpiezaController({this.nivel = 0}) {
    RangeError.checkValueInInterval(nivel, 0, _objetivos.length - 1, 'nivel');
    tablero = List.unmodifiable(
      residuos.where((r) => r.esBasura).take(objetivo),
    );
  }
  static const _objetivos = [3, 6, 8, 12, 15, 18];
  late final List<Residuo> tablero;
  final int nivel;
  final Set<String> _recogidos = {};
  final _recoger = RecogerResiduo();
  static const residuos = [
    Residuo('botella', 'Botella de plástico', esBasura: true),
    Residuo('papel', 'Papel', esBasura: true),
    Residuo('lata', 'Lata de aluminio', esBasura: true),
    Residuo('flor', 'Flor', esBasura: false),
    Residuo('animal', 'Animal', esBasura: false),
    Residuo('lata2', 'Lata', esBasura: true),
    Residuo('papel2', 'Papel', esBasura: true),
    Residuo('botella2', 'Botella', esBasura: true),
    Residuo('funda', 'Funda', esBasura: true),
    Residuo('vidrio', 'Vidrio', esBasura: true),
    Residuo('tapita', 'Tapita', esBasura: true),
    Residuo('carton', 'Cartón', esBasura: true),
    Residuo('vaso', 'Vaso', esBasura: true),
    Residuo('bolsa', 'Bolsa', esBasura: true),
    Residuo('guante', 'Guante', esBasura: true),
    Residuo('envase', 'Envase', esBasura: true),
    Residuo('tela', 'Tela', esBasura: true),
    Residuo('cable', 'Cable', esBasura: true),
    Residuo('cascaron', 'Cáscara', esBasura: true),
    Residuo('metal', 'Metal', esBasura: true),
    Residuo('bateria', 'Batería', esBasura: true),
    Residuo('juguete', 'Juguete', esBasura: true),
  ];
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
