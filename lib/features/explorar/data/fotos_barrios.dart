import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:alojario/core/network/network_config.dart';
import '../domain/entities/barrio.dart';

abstract final class FotosBarrios {
  static const bucket = 'alojario-barrios';
  static const maximo = 1024 * 1024;

  static Future<Uint8List> descargar(
    Barrio barrio,
    Stream<Uint8List> Function(String ruta) abrir,
  ) async {
    final ruta = barrio.foto;
    if (ruta == null || !Barrio.rutaValida(barrio.id, ruta)) {
      throw const FormatException('Referencia de foto inválida');
    }
    final archivo = BytesBuilder(copy: false);
    await for (final bloque in abrir(ruta).timeout(NetworkConfig.timeout)) {
      if (archivo.length + bloque.length > maximo) {
        throw const FormatException('Foto demasiado grande');
      }
      archivo.add(bloque);
    }
    final bytes = archivo.takeBytes();
    if (bytes.length < 5 ||
        bytes[0] != 0xff ||
        bytes[1] != 0xd8 ||
        bytes[2] != 0xff ||
        bytes[bytes.length - 2] != 0xff ||
        bytes.last != 0xd9 ||
        ruta != '${barrio.id}-${sha256.convert(bytes)}.jpg') {
      throw const FormatException('Foto dañada o diferente de la publicada');
    }
    return bytes;
  }
}
