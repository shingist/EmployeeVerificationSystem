import 'dart:convert';

import 'package:crypto/crypto.dart';

String generateDocId(String employeeNumber, String saIdNumber) {
  final raw = "$employeeNumber\_$saIdNumber";
  final bytes = utf8.encode(raw);
  final digest = sha256.convert(bytes);
  return digest.toString();
}
