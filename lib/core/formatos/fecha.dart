import '../error/app_exception.dart';

/// La publicación ya llega con el día de Loja. No convertirlo al huso del dispositivo.
String fechaDeLoja(String dia) {
  final fecha = DateTime.tryParse('${dia}T00:00:00Z');
  if (fecha == null || fecha.toIso8601String().split('T').first != dia) {
    throw AppException.catalogo;
  }
  return '${fecha.day}/${fecha.month}/${fecha.year}';
}
