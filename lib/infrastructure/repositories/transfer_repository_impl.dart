import 'package:drift/drift.dart';

import '../../domain/contracts/transfer_repository.dart';
import '../../domain/contracts/financial_core.dart';
import '../../domain/entities/transfer_group.dart';
import '../database/app_database.dart';
import 'mappers.dart';

class DriftTransferRepository implements TransferRepository {
  DriftTransferRepository(this._db, {FinancialCore? core})
    : _core = core ?? const DartFinancialCore();

  final AppDatabase _db;
  final FinancialCore _core;

  @override
  Future<List<TransferGroup>> getAll({
    String? accountId,
    DateTime? from,
    DateTime? to,
  }) async {
    final query = _db.select(_db.transferGroupsTable)
      ..where((t) {
        var expr = t.deletedAt.isNull();
        if (accountId != null) {
          expr =
              expr &
              (t.sourceAccountId.equals(accountId) |
                  t.destinationAccountId.equals(accountId));
        }
        if (from != null) {
          expr = expr & t.transferDate.isBiggerOrEqualValue(from);
        }
        if (to != null) {
          expr = expr & t.transferDate.isSmallerOrEqualValue(to);
        }
        return expr;
      })
      ..orderBy([(t) => OrderingTerm.desc(t.transferDate)]);
    return (await query.get()).map(transferFromRow).toList();
  }

  @override
  Future<TransferGroup?> getById(String id) async {
    final row = await (_db.select(
      _db.transferGroupsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : transferFromRow(row);
  }

  @override
  Future<void> create(TransferGroup transfer) async {
    _core.validateTransfer(
      sourceAccountId: transfer.sourceAccountId,
      destinationAccountId: transfer.destinationAccountId,
      amount: transfer.amount,
    );
    final accounts =
        await (_db.select(_db.accountsTable)..where(
              (t) =>
                  (t.id.equals(transfer.sourceAccountId) |
                      t.id.equals(transfer.destinationAccountId)) &
                  t.deletedAt.isNull(),
            ))
            .get();
    if (accounts.length != 2) {
      throw ArgumentError('source and destination accounts must exist');
    }
    await _db
        .into(_db.transferGroupsTable)
        .insertOnConflictUpdate(
          TransferGroupsTableCompanion(
            id: Value(transfer.id),
            sourceAccountId: Value(transfer.sourceAccountId),
            destinationAccountId: Value(transfer.destinationAccountId),
            amount: Value(transfer.amount),
            transferDate: Value(transfer.transferDate),
            note: Value(transfer.note),
            createdAt: Value(transfer.createdAt),
            updatedAt: Value(transfer.updatedAt),
            deletedAt: Value(transfer.deletedAt),
          ),
        );
  }

  @override
  Future<void> softDelete(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.transferGroupsTable,
    )..where((t) => t.id.equals(id))).write(
      TransferGroupsTableCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }
}
