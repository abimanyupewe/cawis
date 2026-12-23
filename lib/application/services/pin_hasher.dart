import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:cryptography/cryptography.dart';

/// Stores PINs with Argon2id; verifies legacy salted SHA-256 hashes for upgrade.
abstract final class PinHasher {
  static const _prefix = 'argon2id-v1:';
  static final _algorithm = Argon2id(
    memory: 19456,
    parallelism: 1,
    iterations: 2,
    hashLength: 32,
  );

  static String generateSalt() {
    final random = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => random.nextInt(256)));
  }

  static Future<String> hash(String pin, String salt) async {
    final key = await _algorithm.deriveKeyFromPassword(
      password: pin,
      nonce: base64Url.decode(base64Url.normalize(salt)),
    );
    return '$_prefix${base64UrlEncode(await key.extractBytes())}';
  }

  static bool isValidPin(String pin) => RegExp(r'^\d{4,6}$').hasMatch(pin);

  static bool needsRehash(String encodedHash) =>
      !encodedHash.startsWith(_prefix);

  static Future<bool> verify({
    required String pin,
    required String salt,
    required String expectedHash,
  }) async {
    if (!expectedHash.startsWith(_prefix)) {
      final legacy = sha256.convert(utf8.encode('$salt:$pin')).toString();
      return _constantTimeEquals(legacy, expectedHash);
    }
    try {
      final computed = await hash(pin, salt);
      return _constantTimeEquals(computed, expectedHash);
    } on FormatException {
      return false;
    }
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
