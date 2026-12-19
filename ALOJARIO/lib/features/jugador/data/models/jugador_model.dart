import '../../domain/entities/jugador.dart';

class JugadorModel {
  const JugadorModel({required this.datos});
  final Map<String, dynamic> datos;

  factory JugadorModel.fromEntity(Jugador j) => JugadorModel(
    datos: {
      'nombre': j.nombre,
      'personaje': j.personaje,
      'ultimoPuntaje': j.ultimoPuntaje,
      'mejorPuntaje': j.mejorPuntaje,
      'misionCompletada': j.misionCompletada,
      'gotitas': j.gotitas,
      'puntosLiga': j.puntosLiga,
      'estrellas': j.estrellas,
      'accesorioEquipado': j.accesorioEquipado,
      'accesorioEspalda': j.accesorioEspalda,
      'recompensasCobradas': j.recompensasCobradas,
      'accesorios': j.accesorios,
      'retosCompletados': j.retosCompletados,
    },
  );

  Jugador toEntity() {
    List<String> lista(String key) => List<String>.unmodifiable(
      (datos[key] as List? ?? const []).cast<String>(),
    );
    int numero(String key, [int defecto = 0]) =>
        (datos[key] as num?)?.toInt() ?? defecto;
    return Jugador(
      nombre: (datos['nombre'] as String?) ?? '',
      personaje: (datos['personaje'] as String?) ?? 'Goti',
      ultimoPuntaje: numero('ultimoPuntaje', -1),
      mejorPuntaje: numero('mejorPuntaje', -1),
      misionCompletada: datos['misionCompletada'] == true,
      gotitas: numero('gotitas'),
      puntosLiga: numero('puntosLiga'),
      estrellas: numero('estrellas'),
      accesorioEquipado: datos['accesorioEquipado'] as String?,
      accesorioEspalda: datos['accesorioEspalda'] as String?,
      recompensasCobradas: lista('recompensasCobradas'),
      accesorios: lista('accesorios'),
      retosCompletados: lista('retosCompletados'),
    );
  }
}
