import '../../domain/contracts/account_repository.dart';
import '../../domain/contracts/transfer_repository.dart';
import '../../domain/entities/transfer_group.dart';
import '../../domain/services/financial_validators.dart';
import 'account_use_cases.dart';

class CreateTransfer {
  CreateTransfer(this._transfers, this._accounts, {IdGenerator? idGenerator})
    : _id = idGenerator ?? defaultIdGenerator;

  final TransferRepository _transfers;
  final AccountRepository _accounts;
  final IdGenerator _id;

  Future<TransferGroup> call({
    required String sourceAccountId,
    required String destinationAccountId,
    required int amount,
    DateTime? transferDate,
    String? note,
  }) async {
    FinancialValidators.transfer(
      sourceAccountId: sourceAccountId,
      destinationAccountId: destinationAccountId,
      amount: amount,
    );
    await _validateAccounts(sourceAccountId, destinationAccountId);
    final now = DateTime.now().toUtc();
    final transfer = TransferGroup(
      id: _id(),
      sourceAccountId: sourceAccountId,
      destinationAccountId: destinationAccountId,
      amount: amount,
      transferDate: (transferDate ?? now).toUtc(),
      note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      createdAt: now,
      updatedAt: now,
    );
    await _transfers.create(transfer);
    return transfer;
  }

  Future<void> _validateAccounts(String sourceId, String destinationId) async {
    for (final id in [sourceId, destinationId]) {
      final account = await _accounts.getById(id);
      if (account == null || account.deletedAt != null) {
        throw ArgumentError.value(id, 'accountId', 'account not found');
      }
      if (account.isArchived) {
        throw ArgumentError.value(id, 'accountId', 'account is archived');
      }
    }
  }
}

class UpdateTransfer {
  UpdateTransfer(this._transfers, this._accounts);

  final TransferRepository _transfers;
  final AccountRepository _accounts;

  Future<TransferGroup> call(
    TransferGroup existing, {
    required String sourceAccountId,
    required String destinationAccountId,
    required int amount,
    DateTime? transferDate,
    String? note,
  }) async {
    FinancialValidators.transfer(
      sourceAccountId: sourceAccountId,
      destinationAccountId: destinationAccountId,
      amount: amount,
    );
    for (final id in [sourceAccountId, destinationAccountId]) {
      final account = await _accounts.getById(id);
      if (account == null || account.deletedAt != null) {
        throw ArgumentError.value(id, 'accountId', 'account not found');
      }
    }
    final updated = TransferGroup(
      id: existing.id,
      sourceAccountId: sourceAccountId,
      destinationAccountId: destinationAccountId,
      amount: amount,
      transferDate: (transferDate ?? existing.transferDate).toUtc(),
      note: note?.trim().isEmpty ?? true ? null : note!.trim(),
      createdAt: existing.createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: existing.deletedAt,
    );
    await _transfers.create(updated);
    return updated;
  }
}

class DeleteTransfer {
  DeleteTransfer(this._transfers);

  final TransferRepository _transfers;

  Future<void> call(String id) => _transfers.softDelete(id);
}
