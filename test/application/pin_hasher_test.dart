import 'package:cawis/application/services/pin_hasher.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'dart:convert';

void main() {
  test('uses Argon2id and verifies the PIN', () async {
    const pin = '4826';
    final salt = PinHasher.generateSalt();
    final hash = await PinHasher.hash(pin, salt);

    expect(PinHasher.needsRehash(hash), isFalse);
    expect(
      await PinHasher.verify(pin: pin, salt: salt, expectedHash: hash),
      isTrue,
    );
    expect(
      await PinHasher.verify(pin: '1111', salt: salt, expectedHash: hash),
      isFalse,
    );
  });

  test('accepts legacy SHA-256 so successful unlock can upgrade it', () async {
    const pin = '4826';
    const salt = 'legacy-salt';
    final hash = sha256.convert(utf8.encode('$salt:$pin')).toString();

    expect(PinHasher.needsRehash(hash), isTrue);
    expect(
      await PinHasher.verify(pin: pin, salt: salt, expectedHash: hash),
      isTrue,
    );
    expect(
      await PinHasher.verify(pin: '1111', salt: salt, expectedHash: hash),
      isFalse,
    );
  });
}
