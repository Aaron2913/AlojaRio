/// Mensajes públicos sin detalles técnicos ni datos de la sesión.
class AppException implements Exception {
  const AppException(this.message);
  final String message;
  static const espera = AppException(
    'La conexión está tardando demasiado. Comprueba tu conexión y vuelve a intentarlo.',
  );
  static const conexion = AppException(
    'No pudimos conectar. Comprueba tu conexión y vuelve a intentarlo.',
  );
  static const sesion = AppException(
    'No pudimos recuperar tu sesión. Reintenta desde el mismo dispositivo.',
  );
  static const lectura = AppException(
    'No pudimos leer tu progreso local. Conservamos los datos para que puedas reintentar.',
  );
  static const escritura = AppException(
    'No pudimos guardar en este dispositivo. Revisa el espacio disponible y reintenta.',
  );
  static const actualizar = AppException(
    'El servidor respondió, pero falta actualizar tu perfil. Vuelve a consultar tu progreso.',
  );
  static const configuracion = AppException(
    'Falta configurar la conexión de ALOJARIO. Pide ayuda para revisar el modo de inicio.',
  );

  static String mensaje(Object error, String alternativa) =>
      error is AppException ? error.message : alternativa;
  @override
  String toString() => message;
}
