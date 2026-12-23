import '../entities/transaction.dart';
import '../enums/transaction_type.dart';

abstract interface class TransactionRepository {
  Future<List<Transaction>> getAll({
    DateTime? from,
    DateTime? to,
    String? accountId,
    String? categoryId,
    TransactionType? type,
    String? search,
    bool includeDeleted = false,
  });
  Future<Transaction?> getById(String id);
  Future<void> upsert(Transaction transaction);
  Future<void> softDelete(String id);
}
