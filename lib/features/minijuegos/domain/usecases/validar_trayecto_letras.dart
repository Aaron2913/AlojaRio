import '../entities/palabra_oculta.dart';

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

String normalizarPalabra(String texto) => texto
    .toUpperCase()
    .replaceAll('Á', 'A')
    .replaceAll('É', 'E')
    .replaceAll('Í', 'I')
    .replaceAll('Ó', 'O')
    .replaceAll('Ú', 'U')
    .replaceAll('Ü', 'U');

class ValidarPalabraSopa {
  const ValidarPalabraSopa();
  PalabraOculta? call(
    List<int> seleccion,
    List<PalabraOculta> objetivos,
    Set<String> encontradas, {
    List<String>? filas,
    int? columnas,
  }) {
    final textoSeleccionado = filas == null || columnas == null
        ? null
        : seleccion
              .map((indice) => filas[indice ~/ columnas][indice % columnas])
              .join();
    for (final objetivo in objetivos) {
      if (encontradas.contains(objetivo.texto)) continue;
      // Cuando se proporciona el tablero se reconoce el texto real. Así una
      // segunda aparición accidental de la misma palabra también es válida.
      if (textoSeleccionado != null &&
          normalizarPalabra(textoSeleccionado) ==
              normalizarPalabra(objetivo.texto)) {
        return objetivo;
      }
      if (textoSeleccionado == null &&
          (_iguales(seleccion, objetivo.posiciones) ||
              _iguales(seleccion, objetivo.posiciones.reversed.toList()))) {
        return objetivo;
      }
    }
    return null;
  }

  bool _iguales(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
