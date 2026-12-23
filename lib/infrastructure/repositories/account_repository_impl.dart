import 'package:drift/drift.dart';

import '../../domain/contracts/account_repository.dart';
import '../../domain/entities/account.dart';
import '../../domain/services/finance_calculator.dart';
import '../database/app_database.dart';
import 'mappers.dart';

class DriftAccountRepository implements AccountRepository {
  DriftAccountRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<Account>> getAll({
    bool includeArchived = false,
    bool includeDeleted = false,
  }) async {
    final query = _db.select(_db.accountsTable)
      ..where((t) {
        var expr = includeDeleted ? const Constant(true) : t.deletedAt.isNull();
        if (!includeArchived) expr = expr & t.isArchived.equals(false);
        return expr;
      })
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return (await query.get()).map(accountFromRow).toList();
  }

  @override
  Future<Account?> getById(String id) async {
    final row = await (_db.select(
      _db.accountsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : accountFromRow(row);
  }

  @override
  Future<void> upsert(Account account) async {
    await _db
        .into(_db.accountsTable)
        .insertOnConflictUpdate(
          AccountsTableCompanion(
            id: Value(account.id),
            name: Value(account.name),
            accountType: Value(account.accountType.dbValue),
            provider: Value(account.provider),
            initialBalance: Value(account.initialBalance),
            isArchived: Value(account.isArchived),
            createdAt: Value(account.createdAt),
            updatedAt: Value(account.updatedAt),
            deletedAt: Value(account.deletedAt),
          ),
        );
  }

  @override
  Future<void> archive(String id) async {
    await (_db.update(_db.accountsTable)..where((t) => t.id.equals(id))).write(
      AccountsTableCompanion(
        isArchived: const Value(true),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  @override
  Future<int> getBalance(String accountId) async {
    final account = await getById(accountId);
    if (account == null || account.deletedAt != null) return 0;
    final transactions = await (_db.select(
      _db.transactionsTable,
    )..where((t) => t.accountId.equals(accountId))).get();
    final transfers =
        await (_db.select(_db.transferGroupsTable)..where(
              (t) =>
                  t.sourceAccountId.equals(accountId) |
                  t.destinationAccountId.equals(accountId),
            ))
            .get();
    return FinanceCalculator.accountBalance(
      accountId: accountId,
      initialBalance: account.initialBalance,
      transactions: transactions.map(transactionFromRow),
      transfers: transfers.map(transferFromRow),
    );
  }

  @override
  Future<Map<String, int>> getAllBalances({
    bool includeArchived = false,
  }) async {
    final accounts = await getAll(includeArchived: includeArchived);
    final transactions = (await _db.select(_db.transactionsTable).get())
        .map(transactionFromRow)
        .toList();
    final transfers = (await _db.select(_db.transferGroupsTable).get())
        .map(transferFromRow)
        .toList();
    return {
      for (final account in accounts)
        account.id: FinanceCalculator.accountBalance(
          accountId: account.id,
          initialBalance: account.initialBalance,
          transactions: transactions,
          transfers: transfers,
        ),
    };
  }
}
