import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';

/// Entidad del jugador independiente de Flutter y del almacenamiento.
class Jugador {
  const Jugador({
    required this.nombre,
    required this.personaje,
    this.ultimoPuntaje = -1,
    this.mejorPuntaje = -1,
    bool misionCompletada = false,
    this.gotitas = 0,
    this.puntosLiga = 0,
    this.estrellas = 0,
    this.accesorioEquipado,
    this.accesorioEspalda,
    this.recompensasCobradas = const [],
    this.accesorios = const [],
    this.retosCompletados = const [],
    this.recordsTrivia = const {},
    this.preciosPagados = const {},
    this.pasosMapa = const {},
  }) : _misionAnterior = misionCompletada;
  final String nombre;
  final String personaje;
  final int ultimoPuntaje;
  final int mejorPuntaje;
  final bool _misionAnterior;
  bool get misionCompletada =>
      _misionAnterior ||
      retosCompletados.contains(ProgressionNiveles.misionAnterior) ||
      retosCompletados.contains(JuegoNivel.limpieza.actividad(1));

  // Los indicadores de perfiles antiguos pueden coexistir con sus actividades.
  int get actividadesCompletadas {
    final ids = retosCompletados.map(ProgressionNiveles.equivalente).toSet();
    if (misionCompletada) ids.add(JuegoNivel.limpieza.actividad(1));
    if (mejorPuntaje >= 0) ids.add(ProgressionNiveles.triviaClasica);
    return ids.length;
  }

  int get nivelGuardian => 1 + actividadesCompletadas ~/ 3;

  /// Saldo gastable; nunca puede ser negativo.
  final int gotitas;

  /// Puntuación histórica; las compras no descuentan los puntos de liga.
  final int puntosLiga;
  final int estrellas;

  /// Accesorio de cabeza: sombrero, gorro o corona.
  final String? accesorioEquipado;

  /// Accesorio de espalda: mochila. Se equipa independientemente.
  final String? accesorioEspalda;
  final List<String> recompensasCobradas;
  bool cobro(String id) => ProgressionNiveles.cobrada(id, recompensasCobradas);
  final List<String> accesorios;
  final List<String> retosCompletados;

  // Una ausencia representa información histórica desconocida, no cero.
  final Map<String, int> recordsTrivia;
  final Map<String, int> preciosPagados;
  final Map<String, List<int>> pasosMapa;

  Jugador conPasos(String actividad, List<int> pasos) => copyWith(
    pasosMapa: {...pasosMapa, actividad: List<int>.unmodifiable(pasos)},
  );

  Jugador copyWith({
    String? nombre,
    String? personaje,
    int? ultimoPuntaje,
    int? mejorPuntaje,
    bool? misionCompletada,
    int? gotitas,
    int? puntosLiga,
    int? estrellas,
    String? accesorioEquipado,
    bool quitarAccesorio = false,
    String? accesorioEspalda,
    bool quitarAccesorioEspalda = false,
    List<String>? recompensasCobradas,
    List<String>? accesorios,
    List<String>? retosCompletados,
    Map<String, int>? recordsTrivia,
    Map<String, int>? preciosPagados,
    Map<String, List<int>>? pasosMapa,
  }) => Jugador(
    nombre: nombre ?? this.nombre,
    personaje: personaje ?? this.personaje,
    ultimoPuntaje: ultimoPuntaje ?? this.ultimoPuntaje,
    mejorPuntaje: mejorPuntaje ?? this.mejorPuntaje,
    misionCompletada: misionCompletada ?? this.misionCompletada,
    gotitas: gotitas ?? this.gotitas,
    puntosLiga: puntosLiga ?? this.puntosLiga,
    estrellas: estrellas ?? this.estrellas,
    accesorioEquipado: quitarAccesorio
        ? null
        : (accesorioEquipado ?? this.accesorioEquipado),
    accesorioEspalda: quitarAccesorioEspalda
        ? null
        : (accesorioEspalda ?? this.accesorioEspalda),
    recompensasCobradas: List.unmodifiable(
      recompensasCobradas ?? this.recompensasCobradas,
    ),
    accesorios: List.unmodifiable(accesorios ?? this.accesorios),
    recordsTrivia: Map.unmodifiable(recordsTrivia ?? this.recordsTrivia),
    preciosPagados: Map.unmodifiable(preciosPagados ?? this.preciosPagados),
    pasosMapa: Map.unmodifiable(pasosMapa ?? this.pasosMapa),
    retosCompletados: List.unmodifiable(
      retosCompletados ?? this.retosCompletados,
    ),
  );
}
