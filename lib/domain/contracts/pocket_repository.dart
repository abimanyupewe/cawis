import '../entities/pocket.dart';
import '../entities/pocket_transaction.dart';

abstract interface class PocketRepository {
  Future<List<Pocket>> getAll({
    bool includeArchived = false,
    bool includeDeleted = false,
  });
  Future<Pocket?> getById(String id);
  Future<void> upsert(Pocket pocket);
  Future<int> getBalance(String pocketId);
  Future<List<PocketTransaction>> getHistory(String pocketId);

  Future<void> allocate({
    required String id,
    required String pocketId,
    required int amount,
    DateTime? createdAt,
  });

  Future<void> withdraw({
    required String id,
    required String pocketId,
    required int amount,
    DateTime? createdAt,
  });

  Future<void> move({
    required String outId,
    required String inId,
    required String sourcePocketId,
    required String destinationPocketId,
    required int amount,
    DateTime? createdAt,
  });
}
