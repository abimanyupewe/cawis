import '../entities/budget.dart';

abstract interface class BudgetRepository {
  Future<List<Budget>> getAll({
    String? categoryId,
    bool includeDeleted = false,
  });
  Future<Budget?> getById(String id);
  Future<void> upsert(Budget budget);
  Future<void> softDelete(String id);
  Future<int> getSpent(String budgetId);
}
