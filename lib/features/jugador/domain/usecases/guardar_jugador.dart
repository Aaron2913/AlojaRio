import '../repositories/jugador_repository.dart';

class GuardarJugador {
  const GuardarJugador(this.repository);
  final JugadorRepository repository;
  static const maximo = 24;
  static const mascotas = {'Goti', 'Tuga', 'Coli'};

  static bool apodoValido(String nombre) {
    final limpio = nombre.trim();
    return limpio.isNotEmpty &&
        limpio.runes.length <= maximo &&
        !RegExp(r'[\x00-\x1F\x7F]').hasMatch(limpio);
  }

  static void validarMascota(String personaje) {
    if (!mascotas.contains(personaje)) {
      throw ArgumentError('Compañero no válido');
    }
  }

  Future<void> call({required String nombre, required String personaje}) async {
    if (!apodoValido(nombre)) throw ArgumentError('Apodo no válido');
    validarMascota(personaje);
    await repository.registrar(nombre: nombre.trim(), personaje: personaje);
  }
}
