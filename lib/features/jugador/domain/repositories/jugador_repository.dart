import '../entities/jugador.dart';
import '../entities/resultado_actividad.dart';
import '../usecases/comprar_accesorio.dart';

/// La interfaz publica operaciones completas. Solo se muestra el último perfil confirmado.
abstract interface class JugadorRepository {
  bool get enNube;
  Jugador? obtener();
  Future<void> cargar();
  Future<Map<String, dynamic>?> leerProgresoJuego(String juego);
  Future<void> guardarProgresoJuego(String juego, Map<String, dynamic> datos);
  Future<void> registrar({required String nombre, required String personaje});
  Future<void> actualizarMascota(String personaje);

  /// El importe para DEMO nunca se envía al servidor.
  Future<ResultadoActividad> completarActividad(
    String id, {
    int? puntaje,
    int premioLocal = 0,
  });
  Future<ResultadoCompra> comprarAccesorio(String id);
  Future<bool> equiparAccesorio(String id);
}
