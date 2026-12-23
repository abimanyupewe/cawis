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
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      for (final (table, type, softDelete, timestamp) in const [
        ('accounts', 'account', true, 'updated_at'),
        ('categories', 'category', true, 'updated_at'),
        ('transfer_groups', 'transfer_group', true, 'updated_at'),
        ('transactions', 'transaction', true, 'updated_at'),
        ('pockets', 'pocket', true, 'updated_at'),
        ('pocket_transactions', 'pocket_transaction', false, 'created_at'),
        ('budgets', 'budget', true, 'updated_at'),
        ('financial_goals', 'financial_goal', true, 'updated_at'),
        ('goal_contributions', 'goal_contribution', false, 'created_at'),
      ]) {
        final deleted = softDelete ? 'NEW.deleted_at IS NOT NULL' : '0';
        for (final event in ['INSERT', 'UPDATE']) {
          await customStatement(
            '''CREATE TRIGGER IF NOT EXISTS sync_${table}_${event.toLowerCase()} AFTER $event ON $table
          WHEN COALESCE((SELECT value FROM app_settings WHERE key='sync_remote_apply'),'false')!='true'
          BEGIN
            INSERT INTO sync_metadata(id,entity_type,entity_id,sync_status,updated_at)
            VALUES('$type:' || NEW.id,'$type',NEW.id,CASE WHEN $deleted THEN 'PENDING_DELETE' ELSE 'PENDING_SYNC' END,NEW.$timestamp)
            ON CONFLICT(entity_type,entity_id) DO UPDATE SET sync_status=excluded.sync_status,last_error=NULL,updated_at=excluded.updated_at;
          END''',
          );
        }
      }
    },
    onCreate: (m) async {
      await m.createAll();
      await seedDefaultCategories(this);
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(syncMetadataTable, syncMetadataTable.serverRevision);
        await m.addColumn(syncMetadataTable, syncMetadataTable.lastError);
      }
    },
  );
}
