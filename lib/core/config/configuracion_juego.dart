import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../error/app_exception.dart';

abstract final class ConfiguracionJuego {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublicKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );
  static bool get usarSupabase =>
      supabaseUrl.isNotEmpty && supabasePublicKey.isNotEmpty;
  static const demoPermitida = bool.fromEnvironment('ALOJARIO_DEMO');
  static void validar({
    required String url,
    required String clave,
    required bool demo,
  }) {
    if (!kReleaseMode && demo && url.isEmpty && clave.isEmpty) return;
    final uri = Uri.tryParse(url);
    if (demo ||
        uri == null ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        !(uri.scheme == 'https' ||
            (uri.scheme == 'http' &&
                ['localhost', '127.0.0.1'].contains(uri.host))) ||
        !_claveDeCliente(clave)) {
      throw AppException.configuracion;
    }
  }

  // Filtro de configuración, no autentica la clave. Supabase verifica el JWT.
  static bool _claveDeCliente(String clave) {
    if (RegExp(r'^sb_publishable_[A-Za-z0-9_-]+$').hasMatch(clave)) return true;
    final partes = clave.split('.');
    if (partes.length != 3 ||
        partes.any((parte) => !RegExp(r'^[A-Za-z0-9_-]+$').hasMatch(parte))) {
      return false;
    }
    try {
      final bytes = base64Url.decode(base64Url.normalize(partes[1]));
      final datos = jsonDecode(utf8.decode(bytes));
      return datos is Map && datos['role'] == 'anon';
    } on FormatException {
      return false;
    }
  }
}
