import 'dart:async';
import '../error/app_exception.dart';

abstract final class NetworkConfig {
  static const Duration timeout = Duration(seconds: 12);

  static Future<T> esperar<T>(
    Future<T> operacion, {
    Duration limite = timeout,
  }) async {
    try {
      return await operacion.timeout(limite);
    } on TimeoutException {
      throw AppException.espera;
    }
  }
}
