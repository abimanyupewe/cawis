import 'package:drift/drift.dart';

@DataClassName('AccountRow')
class AccountsTable extends Table {
  @override
  String get tableName => 'accounts';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get accountType => text()();
  TextColumn get provider => text().nullable()();
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (account_type IN ('BANK', 'E_WALLET', 'CASH', 'OTHER'))",
  ];
}

@DataClassName('CategoryRow')
class CategoriesTable extends Table {
  @override
  String get tableName => 'categories';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get type => text()();
  TextColumn get icon => text().nullable()();
  TextColumn get color => text().nullable()();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (type IN ('INCOME', 'EXPENSE'))",
  ];
}

@DataClassName('TransferGroupRow')
class TransferGroupsTable extends Table {
  @override
  String get tableName => 'transfer_groups';

  TextColumn get id => text()();
  @ReferenceName('sourceTransfers')
  TextColumn get sourceAccountId => text().references(AccountsTable, #id)();
  @ReferenceName('destinationTransfers')
  TextColumn get destinationAccountId =>
      text().references(AccountsTable, #id)();
  IntColumn get amount => integer()();
  DateTimeColumn get transferDate => dateTime()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (amount > 0)',
    'CHECK (source_account_id <> destination_account_id)',
  ];
}

@DataClassName('TransactionRow')
@TableIndex(name: 'idx_transactions_account', columns: {#accountId})
@TableIndex(name: 'idx_transactions_category', columns: {#categoryId})
@TableIndex(name: 'idx_transactions_date', columns: {#transactionDate})
@TableIndex(name: 'idx_transactions_type', columns: {#type})
class TransactionsTable extends Table {
  @override
  String get tableName => 'transactions';

  TextColumn get id => text()();
  TextColumn get accountId => text().references(AccountsTable, #id)();
  TextColumn get categoryId =>
      text().nullable().references(CategoriesTable, #id)();
  TextColumn get type => text()();
  IntColumn get amount => integer()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get transactionDate => dateTime()();
  TextColumn get source => text()();
  TextColumn get externalReference => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (type IN ('INCOME', 'EXPENSE'))",
    'CHECK (amount > 0)',
    "CHECK (source IN ('MANUAL', 'NOTIFICATION'))",
  ];
}

@DataClassName('PocketRow')
class PocketsTable extends Table {
  @override
  String get tableName => 'pockets';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('ACTIVE'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (status IN ('ACTIVE', 'ARCHIVED'))",
  ];
}

@DataClassName('PocketTransactionRow')
@TableIndex(name: 'idx_pocket_transactions_pocket', columns: {#pocketId})
class PocketTransactionsTable extends Table {
  @override
  String get tableName => 'pocket_transactions';

  TextColumn get id => text()();
  TextColumn get pocketId => text().references(PocketsTable, #id)();
  TextColumn get type => text()();
  IntColumn get amount => integer()();
  TextColumn get referenceId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (type IN ('ALLOCATE', 'WITHDRAW', 'MOVE_IN', 'MOVE_OUT'))",
    'CHECK (amount > 0)',
  ];
}

@DataClassName('BudgetRow')
@TableIndex(name: 'idx_budgets_category', columns: {#categoryId})
class BudgetsTable extends Table {
  @override
  String get tableName => 'budgets';

  TextColumn get id => text()();
  TextColumn get categoryId => text().references(CategoriesTable, #id)();
  TextColumn get name => text().nullable()();
  IntColumn get amount => integer()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (amount > 0)',
    'CHECK (end_date >= start_date)',
  ];
}

@DataClassName('FinancialGoalRow')
@TableIndex(name: 'idx_financial_goals_pocket', columns: {#pocketId})
class FinancialGoalsTable extends Table {
  @override
  String get tableName => 'financial_goals';

  TextColumn get id => text()();
  TextColumn get pocketId => text().nullable().references(PocketsTable, #id)();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  IntColumn get targetAmount => integer()();
  DateTimeColumn get deadline => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('ACTIVE'))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'CHECK (target_amount > 0)',
    "CHECK (status IN ('ACTIVE', 'COMPLETED', 'ARCHIVED'))",
  ];
}

@DataClassName('GoalContributionRow')
@TableIndex(name: 'idx_goal_contributions_goal', columns: {#goalId})
class GoalContributionsTable extends Table {
  @override
  String get tableName => 'goal_contributions';

  TextColumn get id => text()();
  TextColumn get goalId => text().references(FinancialGoalsTable, #id)();
  IntColumn get amount => integer()();
  TextColumn get referenceId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => ['CHECK (amount > 0)'];
}

@DataClassName('NotificationReviewRow')
class NotificationReviewsTable extends Table {
  @override
  String get tableName => 'notification_reviews';

  TextColumn get id => text()();
  TextColumn get packageName => text()();
  IntColumn get parsedAmount => integer().nullable()();
  TextColumn get parsedType => text().nullable()();
  TextColumn get parsedAccount => text().nullable()();
  DateTimeColumn get parsedDate => dateTime().nullable()();
  TextColumn get reviewStatus =>
      text().withDefault(const Constant('PENDING'))();
  TextColumn get errorReason => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (review_status IN ('PENDING', 'ACCEPTED', 'DISMISSED'))",
  ];
}

@DataClassName('SyncMetadataRow')
@TableIndex(name: 'idx_sync_metadata_status', columns: {#syncStatus})
class SyncMetadataTable extends Table {
  @override
  String get tableName => 'sync_metadata';

  TextColumn get id => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get syncStatus => text()();
  DateTimeColumn get syncedAt => dateTime().nullable()();
  IntColumn get serverRevision => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    'UNIQUE (entity_type, entity_id)',
    "CHECK (sync_status IN ('LOCAL_ONLY', 'PENDING_SYNC', 'SYNCED', 'SYNC_FAILED', 'PENDING_DELETE'))",
  ];
}

@DataClassName('AppSettingRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  TextColumn get key => text()();
  TextColumn get value => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {key};
}
