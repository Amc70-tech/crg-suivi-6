import 'package:crypto/crypto.dart' as crypto;
import 'dart:convert';

/// Utilitaire de hachage MD5 pour les mots de passe (compatibilité avec l'existant).
class CryptoHelper {
  static String md5(String input) {
    var bytes = utf8.encode(input);
    var digest = crypto.md5.convert(bytes);
    return digest.toString();
  }
}