import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

abstract final class DatabaseEncryption {
  static String escape(String value) => value.replaceAll("'", "''");

  static Future<void> migratePlaintext({
    required File plaintext,
    required File encrypted,
    required String key,
  }) async {
    if (await encrypted.exists()) {
      _verify(encrypted.path, key);
      if (await plaintext.exists()) await plaintext.delete();
      return;
    }
    if (!await plaintext.exists()) return;

    final temporary = File('${encrypted.path}.tmp');
    if (await temporary.exists()) await temporary.delete();

    try {
      final source = sqlite3.open(plaintext.path, mode: OpenMode.readOnly);
      try {
        source.execute("VACUUM INTO '${escape(temporary.path)}'");
      } finally {
        source.close();
      }

      final copy = sqlite3.open(temporary.path);
      try {
        copy.execute("PRAGMA rekey = '${escape(key)}'");
      } finally {
        copy.close();
      }

      _verify(temporary.path, key);
      await temporary.rename(encrypted.path);
      _verify(encrypted.path, key);
      await plaintext.delete();
    } catch (_) {
      if (await temporary.exists()) await temporary.delete();
      rethrow;
    }
  }

  static void _verify(String path, String key) {
    final database = sqlite3.open(path, mode: OpenMode.readOnly);
    try {
      database.execute("PRAGMA key = '${escape(key)}'");
      database.select('SELECT count(*) FROM sqlite_master');
    } finally {
      database.close();
    }
  }
}
