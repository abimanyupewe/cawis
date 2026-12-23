import 'dart:io';

import 'package:cawis/infrastructure/database/database_encryption.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test(
    'migrates plaintext SQLite to an encrypted file and keeps its rows',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'cawis-encryption-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final plaintext = File('${directory.path}/legacy.sqlite');
      final encrypted = File('${directory.path}/encrypted.sqlite');
      sqlite3.open(plaintext.path)
        ..execute('CREATE TABLE records (value TEXT)')
        ..execute("INSERT INTO records VALUES ('private')")
        ..close();

      await DatabaseEncryption.migratePlaintext(
        plaintext: plaintext,
        encrypted: encrypted,
        key: 'a' * 64,
      );

      expect(await plaintext.exists(), isFalse);
      expect(await encrypted.exists(), isTrue);
      final header = String.fromCharCodes(
        (await encrypted.readAsBytes()).take(16),
      );
      expect(header, isNot('SQLite format 3\u0000'));
      final database = sqlite3.open(encrypted.path)
        ..execute("PRAGMA key = '${'a' * 64}'");
      expect(
        database.select('SELECT value FROM records').single['value'],
        'private',
      );
      database.close();

      expect(() {
        final wrongKey = sqlite3.open(encrypted.path)
          ..execute("PRAGMA key = '${'b' * 64}'");
        try {
          wrongKey.select('SELECT count(*) FROM sqlite_master');
        } finally {
          wrongKey.close();
        }
      }, throwsA(isA<SqliteException>()));
    },
  );
}
