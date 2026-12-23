import '../entities/financial_goal.dart';
import '../entities/goal_contribution.dart';

abstract interface class FinancialGoalRepository {
  Future<List<FinancialGoal>> getAll({
    bool includeArchived = false,
    bool includeDeleted = false,
  });
  Future<FinancialGoal?> getById(String id);
  Future<void> upsert(FinancialGoal goal);
  Future<void> softDelete(String id);
  Future<int> getContributed(String goalId);
  Future<void> addContribution(GoalContribution contribution);
}
