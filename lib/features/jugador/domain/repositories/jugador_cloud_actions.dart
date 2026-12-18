import '../entities/resultado_actividad.dart';
import '../usecases/comprar_accesorio.dart';

/// Contrato de operaciones remotas: el dominio no depende de Supabase.
/// La base de datos verifica puntos, premios y compras de forma atómica.
abstract class JugadorCloudActions {
  Future<void> cargar();
  Future<Map<String, dynamic>?> leerProgresoJuego(String juego);
  Future<void> guardarProgresoJuego(String juego, Map<String, dynamic> datos);
  Future<void> registrar({required String nombre, required String personaje});
  Future<void> actualizarMascota(String personaje);
  Future<ResultadoActividad> completarActividad(String id, {int? puntaje});
  Future<ResultadoCompra> comprarAccesorio(String id);
  Future<bool> equiparAccesorio(String id);
}
