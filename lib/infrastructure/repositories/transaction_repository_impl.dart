import 'package:drift/drift.dart';

import '../../domain/contracts/transaction_repository.dart';
import '../../domain/contracts/financial_core.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/enums/transaction_type.dart';
import '../database/app_database.dart';
import 'mappers.dart';

class DriftTransactionRepository implements TransactionRepository {
  DriftTransactionRepository(this._db, {FinancialCore? core})
    : _core = core ?? const DartFinancialCore();

  final AppDatabase _db;
  final FinancialCore _core;

  @override
  Future<List<Transaction>> getAll({
    DateTime? from,
    DateTime? to,
    String? accountId,
    String? categoryId,
    TransactionType? type,
    String? search,
    bool includeDeleted = false,
  }) async {
    final query = _db.select(_db.transactionsTable)
      ..where((t) {
        var expr = includeDeleted ? const Constant(true) : t.deletedAt.isNull();
        if (from != null) {
          expr = expr & t.transactionDate.isBiggerOrEqualValue(from);
        }
        if (to != null) {
          expr = expr & t.transactionDate.isSmallerOrEqualValue(to);
        }
        if (accountId != null) expr = expr & t.accountId.equals(accountId);
        if (categoryId != null) expr = expr & t.categoryId.equals(categoryId);
        if (type != null) expr = expr & t.type.equals(type.dbValue);
        if (search != null && search.isNotEmpty) {
          expr = expr & t.description.like('%$search%');
        }
        return expr;
      })
      ..orderBy([
        (t) => OrderingTerm.desc(t.transactionDate),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    return (await query.get()).map(transactionFromRow).toList();
  }

  @override
  Future<Transaction?> getById(String id) async {
    final row = await (_db.select(
      _db.transactionsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : transactionFromRow(row);
  }

  @override
  Future<void> upsert(Transaction transaction) async {
    _core.validateAmount(transaction.amount);
    await _db
        .into(_db.transactionsTable)
        .insertOnConflictUpdate(
          TransactionsTableCompanion(
            id: Value(transaction.id),
            accountId: Value(transaction.accountId),
            categoryId: Value(transaction.categoryId),
            type: Value(transaction.type.dbValue),
            amount: Value(transaction.amount),
            description: Value(transaction.description),
            transactionDate: Value(transaction.transactionDate),
            source: Value(transaction.source.dbValue),
            externalReference: Value(transaction.externalReference),
            createdAt: Value(transaction.createdAt),
            updatedAt: Value(transaction.updatedAt),
            deletedAt: Value(transaction.deletedAt),
          ),
        );
  }

  @override
  Future<void> softDelete(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.transactionsTable,
    )..where((t) => t.id.equals(id))).write(
      TransactionsTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}
