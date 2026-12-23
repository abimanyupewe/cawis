import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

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
          final file = File(p.join(dir.path, 'cawis.sqlite'));
          return NativeDatabase(file);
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
