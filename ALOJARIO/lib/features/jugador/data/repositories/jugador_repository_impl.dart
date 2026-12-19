import 'package:alojario/features/minijuegos/domain/progression_niveles.dart';
import '../../domain/entities/jugador.dart';
import '../../domain/entities/resultado_actividad.dart';
import '../../domain/repositories/jugador_repository.dart';
import '../../domain/usecases/comprar_accesorio.dart';
import '../../domain/usecases/otorgar_gotitas.dart';
import '../datasources/jugador_memory_datasource.dart';
import '../models/jugador_model.dart';

class JugadorRepositoryImpl implements JugadorRepository {
  const JugadorRepositoryImpl(this.datasource);
  final JugadorMemoryDataSource datasource;
  @override
  bool get enNube => false;
  @override
  Future<void> cargar() => datasource.cargar();
  @override
  Jugador? obtener() => datasource.leer()?.toEntity();

  Jugador get _actual =>
      obtener() ?? (throw StateError('No existe un perfil activo.'));
  Future<void> _guardar(Jugador jugador) =>
      datasource.guardar(JugadorModel.fromEntity(jugador));

  @override
  Future<void> registrar({required String nombre, required String personaje}) =>
      _guardar(
        obtener()?.copyWith(nombre: nombre, personaje: personaje) ??
            Jugador(nombre: nombre, personaje: personaje),
      );

  @override
  Future<void> actualizarMascota(String personaje) =>
      _guardar(_actual.copyWith(personaje: personaje));

  @override
  Future<Map<String, dynamic>?> leerProgresoJuego(String juego) async =>
      datasource.leerPartida(juego);
  @override
  Future<void> guardarProgresoJuego(String juego, Map<String, dynamic> datos) =>
      datasource.guardarPartida(juego, datos);

  @override
  Future<ResultadoActividad> completarActividad(
    String id, {
    int? puntaje,
    int premioLocal = 0,
  }) async {
    var perfil = _actual;
    final cobrada = perfil.cobro(id);
    final nueva = !perfil.retosCompletados.contains(id);
    final importe = nueva && !cobrada ? premioLocal : 0;
    final trivia = id == ProgressionNiveles.triviaClasica;
    if (trivia) {
      if (puntaje == null || puntaje < 0 || puntaje > 5) {
        throw ArgumentError('Puntaje inválido');
      }
      perfil = perfil.copyWith(
        ultimoPuntaje: puntaje,
        mejorPuntaje: puntaje > perfil.mejorPuntaje
            ? puntaje
            : perfil.mejorPuntaje,
      );
    }
    if (nueva) {
      perfil = perfil.copyWith(
        retosCompletados: [...perfil.retosCompletados, id],
      );
      if (importe > 0) perfil = OtorgarGotitas.acreditar(perfil, id, importe);
    }
    if (nueva || trivia) await _guardar(perfil);
    return ResultadoActividad(
      nueva: nueva,
      premio: importe,
      yaCobrada: cobrada,
    );
  }

  @override
  Future<ResultadoCompra> comprarAccesorio(String id) async {
    final (resultado, perfil) = ComprarAccesorio.evaluar(obtener(), id);
    if (perfil != null) await _guardar(perfil);
    return resultado;
  }

  @override
  Future<bool> equiparAccesorio(String id) async {
    final perfil = _actual;
    if (!perfil.accesorios.contains(id)) return false;
    await _guardar(ComprarAccesorio.equipar(perfil, id));
    return true;
  }
}
