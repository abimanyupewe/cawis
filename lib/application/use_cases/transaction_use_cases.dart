import '../../domain/contracts/account_repository.dart';
import '../../domain/contracts/category_repository.dart';
import '../../domain/contracts/transaction_repository.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/enums/transaction_source.dart';
import '../../domain/enums/transaction_type.dart';
import '../../domain/services/financial_validators.dart';
import 'account_use_cases.dart';

class CreateTransaction {
  CreateTransaction(
    this._transactions,
    this._accounts,
    this._categories, {
    IdGenerator? idGenerator,
  }) : _id = idGenerator ?? defaultIdGenerator;

  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final IdGenerator _id;

  Future<Transaction> call({
    required String accountId,
    String? categoryId,
    required TransactionType type,
    required int amount,
    String? description,
    DateTime? transactionDate,
    TransactionSource source = TransactionSource.manual,
    String? externalReference,
  }) async {
    FinancialValidators.amountPositive(amount);
    await _validateRefs(
      accountId: accountId,
      categoryId: categoryId,
      type: type,
    );
    final now = DateTime.now().toUtc();
    final transaction = Transaction(
      id: _id(),
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      amount: amount,
      description: description?.trim().isEmpty ?? true
          ? null
          : description!.trim(),
      transactionDate: (transactionDate ?? now).toUtc(),
      source: source,
      externalReference: externalReference,
      createdAt: now,
      updatedAt: now,
    );
    await _transactions.upsert(transaction);
    return transaction;
  }

  Future<void> _validateRefs({
    required String accountId,
    required String? categoryId,
    required TransactionType type,
  }) async {
    final account = await _accounts.getById(accountId);
    if (account == null || account.deletedAt != null) {
      throw ArgumentError.value(accountId, 'accountId', 'account not found');
    }
    if (account.isArchived) {
      throw ArgumentError.value(accountId, 'accountId', 'account is archived');
    }
    if (categoryId != null) {
      final category = await _categories.getById(categoryId);
      if (category == null ||
          category.deletedAt != null ||
          category.type != type) {
        throw ArgumentError.value(
          categoryId,
          'categoryId',
          'category must match transaction type',
        );
      }
    }
  }
}

class UpdateTransaction {
  UpdateTransaction(this._transactions, this._accounts, this._categories);

  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final CategoryRepository _categories;

  Future<Transaction> call(
    Transaction existing, {
    required String accountId,
    String? categoryId,
    required TransactionType type,
    required int amount,
    String? description,
    DateTime? transactionDate,
  }) async {
    FinancialValidators.amountPositive(amount);
    final account = await _accounts.getById(accountId);
    if (account == null || account.deletedAt != null) {
      throw ArgumentError.value(accountId, 'accountId', 'account not found');
    }
    if (categoryId != null) {
      final category = await _categories.getById(categoryId);
      if (category == null ||
          category.deletedAt != null ||
          category.type != type) {
        throw ArgumentError.value(
          categoryId,
          'categoryId',
          'category must match transaction type',
        );
      }
    }
    final updated = Transaction(
      id: existing.id,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      amount: amount,
      description: description?.trim().isEmpty ?? true
          ? null
          : description!.trim(),
      transactionDate: (transactionDate ?? existing.transactionDate).toUtc(),
      source: existing.source,
      externalReference: existing.externalReference,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: existing.deletedAt,
    );
    await _transactions.upsert(updated);
    return updated;
  }
}

class DeleteTransaction {
  DeleteTransaction(this._transactions);

  final TransactionRepository _transactions;

  Future<void> call(String id) => _transactions.softDelete(id);
}
