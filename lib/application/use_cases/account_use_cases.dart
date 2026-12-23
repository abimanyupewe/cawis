import 'package:uuid/uuid.dart';

import '../../domain/contracts/account_repository.dart';
import '../../domain/entities/account.dart';
import '../../domain/enums/account_type.dart';

typedef IdGenerator = String Function();

String defaultIdGenerator() => const Uuid().v4();

class CreateAccount {
  CreateAccount(this._repository, {IdGenerator? idGenerator})
    : _id = idGenerator ?? defaultIdGenerator;

  final AccountRepository _repository;
  final IdGenerator _id;

  Future<Account> call({
    required String name,
    required AccountType accountType,
    String? provider,
    required int initialBalance,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    if (initialBalance < 0) {
      throw ArgumentError.value(
        initialBalance,
        'initialBalance',
        'must not be negative',
      );
    }
    final now = DateTime.now().toUtc();
    final account = Account(
      id: _id(),
      name: trimmed,
      accountType: accountType,
      provider: provider?.trim().isEmpty ?? true ? null : provider!.trim(),
      initialBalance: initialBalance,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.upsert(account);
    return account;
  }
}

class UpdateAccount {
  UpdateAccount(this._repository);

  final AccountRepository _repository;

  Future<Account> call(
    Account account, {
    required String name,
    required AccountType accountType,
    String? provider,
    required int initialBalance,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    if (initialBalance < 0) {
      throw ArgumentError.value(
        initialBalance,
        'initialBalance',
        'must not be negative',
      );
    }
    final updated = Account(
      id: account.id,
      name: trimmed,
      accountType: accountType,
      provider: provider?.trim().isEmpty ?? true ? null : provider!.trim(),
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
