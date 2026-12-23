import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'database_encryption.dart';
import 'seed.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    AccountsTable,
    CategoriesTable,
    TransferGroupsTable,
    TransactionsTable,
    PocketsTable,
    PocketTransactionsTable,
    BudgetsTable,
    FinancialGoalsTable,
    GoalContributionsTable,
    NotificationReviewsTable,
    SyncMetadataTable,
    AppSettingsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.memory() : super(NativeDatabase.memory());

  AppDatabase.file()
    : super(
        LazyDatabase(() async {
          final dir = await getApplicationDocumentsDirectory();
          final legacy = File(p.join(dir.path, 'cawis.sqlite'));
          final file = File(p.join(dir.path, 'cawis.encrypted.sqlite'));
          const storage = FlutterSecureStorage();
          var key = await storage.read(key: 'cawis_database_key_v1');
          if (key == null) {
            final random = Random.secure();
            final bytes = List<int>.generate(32, (_) => random.nextInt(256));
            key = bytes
                .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
                .join();
            await storage.write(key: 'cawis_database_key_v1', value: key);
          }
          final databaseKey = key;
          await DatabaseEncryption.migratePlaintext(
            plaintext: legacy,
            encrypted: file,
            key: databaseKey,
          );
          return NativeDatabase(
            file,
            setup: (database) {
              if (database.select('PRAGMA cipher;').isEmpty) {
                throw StateError('Encrypted SQLite support is unavailable.');
              }
              database.execute(
                "PRAGMA key = '${DatabaseEncryption.escape(databaseKey)}'",
              );
            },
          );
        }),
      );

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
    onCreate: (m) async {
      await m.createAll();
      await seedDefaultCategories(this);
    },
  );
}
