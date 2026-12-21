import 'package:alojario/features/trivia/domain/reglas_trivia.dart';
import 'package:alojario/features/catalogo/domain/catalogo.dart';
import 'package:alojario/core/error/app_exception.dart';
import '../../domain/entities/accesorio.dart';
import '../../domain/entities/jugador.dart';
import '../../domain/usecases/guardar_jugador.dart';

/// El perfil, las actividades y el inventario se publican juntos. Una fila
/// incompleta nunca sustituye a la última lectura válida.
Jugador leerPerfilSupabase(Map<String, dynamic> perfil, Catalogo? catalogo) {
  if (perfil
      case {
        'display_name': final String nombre,
        'mascot': final String mascota,
        'last_score': final int ultimo,
        'best_score': final int mejor,
        'mission_completed': final bool mision,
        'drop_balance': final int saldo,
        'league_points': final int puntos,
        'stars': final int estrellas,
        'equipped_accessory': final String? cabeza,
        'equipped_back': final String? espalda,
        'activities': final List actividades,
        'inventory': final List inventario,
        'exploration': final Map<String, dynamic> exploracion,
      }
      when GuardarJugador.apodoValido(nombre) &&
          nombre == nombre.trim() &&
          GuardarJugador.mascotas.contains(mascota) &&
          ultimo >= -1 &&
          ultimo <= ReglasTrivia.clasica &&
          mejor >= ultimo &&
          (ultimo == -1) == (mejor == -1) &&
          mejor <= ReglasTrivia.clasica &&
          saldo >= 0 &&
          puntos >= 0 &&
          estrellas >= 0 &&
          (cabeza == null ||
              (cabeza != 'mochila' && CatalogoAccesorios.admite(cabeza))) &&
          (espalda == null || espalda == 'mochila')) {
    final completadas = <String>{};
    final premiadas = <String>[];
    final records = <String, int>{};
    final precios = <String, int>{};
    final pasos = <String, List<int>>{};
    for (final fila in actividades) {
      if (fila is! Map) throw AppException.perfilInvalido;
      final id = fila['activity_id'];
      final premio = fila['reward_amount'];
      if (id is! String ||
          id.isEmpty ||
          id.runes.length > 64 ||
          !completadas.add(id) ||
          !fila.containsKey('best_score') ||
          premio is! int ||
          premio < 0 ||
          premio > 100) {
        throw AppException.perfilInvalido;
      }
      final mejorNivel = fila['best_score'];
      if (mejorNivel != null) {
        if (mejorNivel is! int || !ReglasTrivia.recordValido(id, mejorNivel)) {
          throw AppException.perfilInvalido;
        }
        records[id] = mejorNivel;
      }
      if (premio > 0) premiadas.add(id);
    }
    final accesorios = <String>{};
    for (final fila in inventario) {
      if (fila is! Map) throw AppException.perfilInvalido;
      final id = fila['accessory_id'];
      if (id is! String ||
          !CatalogoAccesorios.admite(id) ||
          !accesorios.add(id) ||
          !fila.containsKey('price_paid')) {
        throw AppException.perfilInvalido;
      }
      final precio = fila['price_paid'];
      if (precio != null) {
        if (precio is! int || precio <= 0) throw AppException.perfilInvalido;
        precios[id] = precio;
      }
    }
    if ((cabeza != null && !accesorios.contains(cabeza)) ||
        (espalda != null && !accesorios.contains(espalda))) {
      throw AppException.perfilInvalido;
    }
    for (final entry in exploracion.entries) {
      final valor = entry.value;
      if (catalogo == null ||
          completadas.contains(entry.key) ||
          valor is! Map ||
          valor['version'] is! int ||
          valor['version'] != 1 ||
          valor['edicion'] is! int ||
          valor['edicion'] < 1 ||
          valor['edicion'] > catalogo.revision ||
          valor['pasos'] is! List ||
          (valor['pasos'] as List).any((n) => n is! int)) {
        throw AppException.perfilInvalido;
      }
      final lista = List<int>.unmodifiable(valor['pasos'] as List);
      catalogo.validarPasos(entry.key, lista);
      pasos[entry.key] = lista;
    }
    return Jugador(
      nombre: nombre,
      recordsTrivia: Map.unmodifiable(records),
      preciosPagados: Map.unmodifiable(precios),
      pasosMapa: Map.unmodifiable(pasos),
      personaje: mascota,
      ultimoPuntaje: ultimo,
      mejorPuntaje: mejor,
      misionCompletada: mision,
      gotitas: saldo,
      puntosLiga: puntos,
      estrellas: estrellas,
      accesorioEquipado: cabeza,
      accesorioEspalda: espalda,
      recompensasCobradas: List.unmodifiable(premiadas),
      accesorios: List.unmodifiable(accesorios),
      retosCompletados: List.unmodifiable(completadas),
    );
  }
  throw AppException.perfilInvalido;
}
