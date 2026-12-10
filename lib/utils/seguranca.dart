import 'dart:convert';

import 'package:crypto/crypto.dart';

class Seguranca {
  static String gerarHash(String texto) {
    final bytes = utf8.encode('foundit:$texto');
    return sha256.convert(bytes).toString();
  }

  static String normalizarResposta(String texto) {
    return texto.trim().toLowerCase();
  }
}
