import 'package:alojario/features/catalogo/domain/catalogo.dart';
import 'package:alojario/features/jugador/domain/entities/liga.dart';
import '../entities/jugador.dart';
import '../entities/resultado_actividad.dart';
import '../usecases/comprar_accesorio.dart';

/// La interfaz publica operaciones completas. Solo se muestra el último perfil confirmado.
abstract interface class JugadorRepository {
  bool get enNube;
  Catalogo get catalogo;
  Future<Liga> consultarLiga();
  Jugador? obtener();
  Future<void> cargar();
  Future<void> guardarPasoMapa(String actividad, int paso);
  Future<Map<String, dynamic>?> leerProgresoJuego(String juego);
  Future<void> guardarProgresoJuego(String juego, Map<String, dynamic> datos);
  Future<void> registrar({required String nombre, required String personaje});
  Future<void> actualizarMascota(String personaje);
  Future<void> cambiarApodo(String anterior, String nombre);
  Future<Map<String, String>> partidasPendientes();
  Future<void> descartarPartida(String id, String marca);

  /// El importe para DEMO nunca se envía al servidor.
  Future<ResultadoActividad> completarActividad(
    String id, {
    int? puntaje,
    int premioLocal = 0,
  });
  Future<ResultadoCompra> comprarAccesorio(String id, {int? precio});
  Future<bool> equiparAccesorio(String id);
  Future<bool> quitarAccesorio(String id);
}
