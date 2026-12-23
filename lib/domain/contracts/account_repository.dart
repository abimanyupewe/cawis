import '../entities/account.dart';

abstract interface class AccountRepository {
  Future<List<Account>> getAll({
    bool includeArchived = false,
    bool includeDeleted = false,
  });
  Future<Account?> getById(String id);
  Future<void> upsert(Account account);
  Future<void> archive(String id);
  Future<int> getBalance(String accountId);
  Future<Map<String, int>> getAllBalances({bool includeArchived = false});
}
