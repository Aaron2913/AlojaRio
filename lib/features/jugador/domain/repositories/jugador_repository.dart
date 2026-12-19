import '../entities/jugador.dart';

abstract class JugadorRepository {
  Jugador? obtener();
  void guardar(Jugador jugador);
}
