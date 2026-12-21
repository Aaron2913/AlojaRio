import 'package:supabase_flutter/supabase_flutter.dart';

import '../error/app_exception.dart';

abstract final class ErroresSupabase {
  static bool sesionInvalida(Exception error) => switch (error) {
    AuthException() => true,
    StorageException(:final statusCode) => statusCode == '401',
    PostgrestException(:final code) => const {
      'PT401',
      'PGRST301',
      'PGRST303',
    }.contains(code),
    _ => false,
  };

  static AppException traducir(Exception error) {
    if (sesionInvalida(error)) return AppException.sesion;
    if (error is PostgrestException) {
      return const AppException(
        'El servidor no pudo completar la operación. Revisa tu progreso e inténtalo de nuevo.',
      );
    }
    return AppException.conexion;
  }
}
