import '../../domain/contracts/account_repository.dart';
import '../../domain/contracts/category_repository.dart';
import '../../domain/contracts/financial_core.dart';
import '../../domain/contracts/transaction_repository.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/enums/transaction_source.dart';
import '../../domain/enums/transaction_type.dart';
import 'account_use_cases.dart';

class CreateTransaction {
  CreateTransaction(
    this._transactions,
    this._accounts,
    this._categories, {
    IdGenerator? idGenerator,
    FinancialCore? core,
  }) : _id = idGenerator ?? defaultIdGenerator,
       _core = core ?? const DartFinancialCore();

  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final IdGenerator _id;
  final FinancialCore _core;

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
    _core.validateAmount(amount);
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
      description: _core.normalizeOptionalText(description),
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
    final category = categoryId == null
        ? null
        : await _categories.getById(categoryId);
    _core.validateTransactionRefs(
      accountId: accountId,
      accountExists: account != null,
      accountDeleted: account?.deletedAt != null,
      accountArchived: account?.isArchived ?? false,
      categoryId: categoryId,
      categoryExists: category != null,
      categoryDeleted: category?.deletedAt != null,
      categoryType: category?.type.dbValue,
      transactionType: type.dbValue,
    );
  }
}

class UpdateTransaction {
  UpdateTransaction(
    this._transactions,
    this._accounts,
    this._categories, {
    FinancialCore? core,
  }) : _core = core ?? const DartFinancialCore();

  final TransactionRepository _transactions;
  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final FinancialCore _core;

  Future<Transaction> call(
    Transaction existing, {
    required String accountId,
    String? categoryId,
    required TransactionType type,
    required int amount,
    String? description,
    DateTime? transactionDate,
  }) async {
    _core.validateAmount(amount);
    final account = await _accounts.getById(accountId);
    final category = categoryId == null
        ? null
        : await _categories.getById(categoryId);
    _core.validateTransactionRefs(
      accountId: accountId,
      accountExists: account != null,
      accountDeleted: account?.deletedAt != null,
      accountArchived: account?.isArchived ?? false,
      categoryId: categoryId,
      categoryExists: category != null,
      categoryDeleted: category?.deletedAt != null,
      categoryType: category?.type.dbValue,
      transactionType: type.dbValue,
    );
    final updated = Transaction(
      id: existing.id,
      accountId: accountId,
      categoryId: categoryId,
      type: type,
      amount: amount,
      description: _core.normalizeOptionalText(description),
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
