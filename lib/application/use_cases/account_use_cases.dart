import 'package:uuid/uuid.dart';

import '../../domain/contracts/account_repository.dart';
import '../../domain/contracts/financial_core.dart';
import '../../domain/entities/account.dart';
import '../../domain/enums/account_type.dart';

typedef IdGenerator = String Function();

String defaultIdGenerator() => const Uuid().v4();

class CreateAccount {
  CreateAccount(
    this._repository, {
    IdGenerator? idGenerator,
    FinancialCore? core,
  }) : _id = idGenerator ?? defaultIdGenerator,
       _core = core ?? const DartFinancialCore();

  final AccountRepository _repository;
  final IdGenerator _id;
  final FinancialCore _core;

  Future<Account> call({
    required String name,
    required AccountType accountType,
    String? provider,
    required int initialBalance,
  }) async {
    final trimmed = _core.normalizeRequiredText(name);
    _core.validateNonNegative(initialBalance, name: 'initialBalance');
    final now = DateTime.now().toUtc();
    final account = Account(
      id: _id(),
      name: trimmed,
      accountType: accountType,
      provider: _core.normalizeOptionalText(provider),
      initialBalance: initialBalance,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.upsert(account);
    return account;
  }
}

class UpdateAccount {
  UpdateAccount(this._repository, {FinancialCore? core})
    : _core = core ?? const DartFinancialCore();

  final AccountRepository _repository;
  final FinancialCore _core;

  Future<Account> call(
    Account account, {
    required String name,
    required AccountType accountType,
    String? provider,
    required int initialBalance,
  }) async {
    final trimmed = _core.normalizeRequiredText(name);
    _core.validateNonNegative(initialBalance, name: 'initialBalance');
    final updated = Account(
      id: account.id,
      name: trimmed,
      accountType: accountType,
      provider: _core.normalizeOptionalText(provider),
      initialBalance: initialBalance,
      isArchived: account.isArchived,
      createdAt: account.createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: account.deletedAt,
    );
    await _repository.upsert(updated);
    return updated;
  }
}

class ArchiveAccount {
  ArchiveAccount(this._repository);

  final AccountRepository _repository;

  Future<void> call(String id) => _repository.archive(id);
}
