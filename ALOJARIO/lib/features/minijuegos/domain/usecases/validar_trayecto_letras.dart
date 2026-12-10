/// Reglas de negocio para seleccionar letras adyacentes en línea recta.
class ValidarTrayectoLetras {
  const ValidarTrayectoLetras();
  bool call(List<int> casillas, int siguiente, {required int columnas}) {
    if (casillas.isEmpty) return true;
    if (casillas.contains(siguiente)) return false;
    final anterior = casillas.last;
    final dy = siguiente ~/ columnas - anterior ~/ columnas;
    final dx = siguiente % columnas - anterior % columnas;
    if (dy.abs() > 1 || dx.abs() > 1 || (dy == 0 && dx == 0)) {
      return false;
    }
    if (casillas.length < 2) return true;
    final primera = casillas[0];
    final segunda = casillas[1];
    final dirY = segunda ~/ columnas - primera ~/ columnas;
    final dirX = segunda % columnas - primera % columnas;
    return dy == dirY && dx == dirX;
  }
}
