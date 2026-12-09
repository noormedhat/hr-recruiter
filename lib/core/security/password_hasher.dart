import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

class PasswordHasher {
  const PasswordHasher({this.iterations = 50000});

  final int iterations;

  static const _saltLength = 16;

  String hash(String password) {
    final salt = _randomBytes(_saltLength);
    final key = _pbkdf2(utf8.encode(password), salt, iterations);
    return [
      'pbkdf2',
      iterations,
      base64.encode(salt),
      base64.encode(key),
    ].join(r'$');
  }

  bool verify(String password, String stored) {
    final parts = stored.split(r'$');
    if (parts.length != 4 || parts[0] != 'pbkdf2') return false;

    final storedIterations = int.tryParse(parts[1]);
    if (storedIterations == null || storedIterations < 1) return false;

    try {
      final salt = base64.decode(parts[2]);
      final expected = base64.decode(parts[3]);
      final actual = _pbkdf2(utf8.encode(password), salt, storedIterations);
      return _constantTimeEquals(actual, expected);
    } on FormatException {
      return false;
    }
  }

  Future<String> hashAsync(String password) =>
      Isolate.run(() => hash(password));

  Future<bool> verifyAsync(String password, String stored) =>
      Isolate.run(() => verify(password, stored));

  Uint8List _pbkdf2(List<int> password, List<int> salt, int rounds) {
    final hmac = Hmac(sha256, password);
    var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final result = List<int>.from(u);
    for (var i = 1; i < rounds; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return Uint8List.fromList(result);
  }

  Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}