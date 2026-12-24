import 'package:drift/drift.dart';

import '../../domain/contracts/pocket_repository.dart';
import '../../domain/contracts/financial_core.dart';
import '../../domain/entities/pocket.dart';
import '../../domain/entities/pocket_transaction.dart';
import '../../domain/enums/pocket_transaction_type.dart';
import '../database/app_database.dart';
import '../rust/rust_finance.dart';
import 'mappers.dart';

class DriftPocketRepository implements PocketRepository {
  DriftPocketRepository(this._db, {FinancialCore? core})
    : _core = core ?? const DartFinancialCore();

  final AppDatabase _db;
  final FinancialCore _core;

  @override
  Future<List<Pocket>> getAll({
    bool includeArchived = false,
    bool includeDeleted = false,
  }) async {
    final query = _db.select(_db.pocketsTable)
      ..where((t) {
        var expr = includeDeleted ? const Constant(true) : t.deletedAt.isNull();
        if (!includeArchived) expr = expr & t.status.equals('ACTIVE');
        return expr;
      })
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return (await query.get()).map(pocketFromRow).toList();
  }

  @override
  Future<Pocket?> getById(String id) async {
    final row = await (_db.select(
      _db.pocketsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : pocketFromRow(row);
  }

  @override
  Future<void> upsert(Pocket pocket) async {
    await _db
        .into(_db.pocketsTable)
        .insertOnConflictUpdate(
          PocketsTableCompanion(
            id: Value(pocket.id),
            name: Value(pocket.name),
            description: Value(pocket.description),
            status: Value(pocket.status.dbValue),
            createdAt: Value(pocket.createdAt),
            updatedAt: Value(pocket.updatedAt),
            deletedAt: Value(pocket.deletedAt),
          ),
        );
  }

  Future<void> _requirePocket(String id) async {
    final pocket = await getById(id);
    if (pocket == null ||
        pocket.deletedAt != null ||
        pocket.status.dbValue != 'ACTIVE') {
      throw ArgumentError.value(id, 'pocketId', 'pocket is not available');
    }
  }

  @override
  Future<int> getBalance(String pocketId) async {
    return RustFinance.pocketBalance(await getHistory(pocketId));
  }

  @override
  Future<List<PocketTransaction>> getHistory(String pocketId) async {
    final query = _db.select(_db.pocketTransactionsTable)
      ..where((t) => t.pocketId.equals(pocketId))
      ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]);
    return (await query.get()).map(pocketTransactionFromRow).toList();
  }

  @override
  Future<void> allocate({
    required String id,
    required String pocketId,
    required int amount,
    DateTime? createdAt,
  }) async {
    _core.validateAmount(amount);
    await _requirePocket(pocketId);
    await _insertEntry(
      id: id,
      pocketId: pocketId,
      type: PocketTransactionType.allocate,
      amount: amount,
      createdAt: createdAt ?? DateTime.now().toUtc(),
    );
  }

  @override
  Future<void> withdraw({
    required String id,
    required String pocketId,
    required int amount,
    DateTime? createdAt,
  }) async {
    _core.validatePocketWithdraw(
      amount: amount,
      balance: await getBalance(pocketId),
    );
    await _requirePocket(pocketId);
    await _insertEntry(
      id: id,
      pocketId: pocketId,
      type: PocketTransactionType.withdraw,
      amount: amount,
      createdAt: createdAt ?? DateTime.now().toUtc(),
    );
  }

  @override
  Future<void> move({
    required String outId,
    required String inId,
    required String sourcePocketId,
    required String destinationPocketId,
    required int amount,
    DateTime? createdAt,
  }) async {
    _core.validateTransfer(
      sourceAccountId: sourcePocketId,
      destinationAccountId: destinationPocketId,
      amount: amount,
    );
    _core.validatePocketWithdraw(
      amount: amount,
      balance: await getBalance(sourcePocketId),
    );
    await _requirePocket(sourcePocketId);
    await _requirePocket(destinationPocketId);
    final now = createdAt ?? DateTime.now().toUtc();
    await _db.transaction(() async {
      await _insertEntry(
        id: outId,
        pocketId: sourcePocketId,
        type: PocketTransactionType.moveOut,
        amount: amount,
        referenceId: outId,
        createdAt: now,
      );
      await _insertEntry(
        id: inId,
        pocketId: destinationPocketId,
        type: PocketTransactionType.moveIn,
        amount: amount,
        referenceId: outId,
        createdAt: now,
      );
    });
  }

  Future<void> _insertEntry({
    required String id,
    required String pocketId,
    required PocketTransactionType type,
    required int amount,
    String? referenceId,
    required DateTime createdAt,
  }) async {
    await _db
        .into(_db.pocketTransactionsTable)
        .insert(
          PocketTransactionsTableCompanion(
            id: Value(id),
            pocketId: Value(pocketId),
            type: Value(type.dbValue),
            amount: Value(amount),
            referenceId: Value(referenceId),
            createdAt: Value(createdAt),
          ),
        );
  }
}
