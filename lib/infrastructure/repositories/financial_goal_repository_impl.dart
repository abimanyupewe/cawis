import 'package:drift/drift.dart';

import '../../domain/contracts/financial_goal_repository.dart';
import '../../domain/contracts/financial_core.dart';
import '../../domain/entities/financial_goal.dart';
import '../../domain/entities/goal_contribution.dart';
import '../database/app_database.dart';
import 'mappers.dart';

class DriftFinancialGoalRepository implements FinancialGoalRepository {
  DriftFinancialGoalRepository(this._db, {FinancialCore? core})
    : _core = core ?? const DartFinancialCore();

  final AppDatabase _db;
  final FinancialCore _core;

  @override
  Future<List<FinancialGoal>> getAll({
    bool includeArchived = false,
    bool includeDeleted = false,
  }) async {
    final query = _db.select(_db.financialGoalsTable)
      ..where((t) {
        var expr = includeDeleted ? const Constant(true) : t.deletedAt.isNull();
        if (!includeArchived) expr = expr & t.status.equals('ACTIVE');
        return expr;
      })
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return (await query.get()).map(financialGoalFromRow).toList();
  }

  @override
  Future<FinancialGoal?> getById(String id) async {
    final row = await (_db.select(
      _db.financialGoalsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : financialGoalFromRow(row);
  }

  @override
  Future<void> upsert(FinancialGoal goal) async {
    _core.validateGoalTarget(goal.targetAmount);
    if (goal.pocketId != null) {
      final pocket = await (_db.select(
        _db.pocketsTable,
      )..where((t) => t.id.equals(goal.pocketId!))).getSingleOrNull();
      if (pocket == null || pocket.deletedAt != null) {
        throw ArgumentError.value(
          goal.pocketId,
          'pocketId',
          'goal pocket does not exist',
        );
      }
    }
    await _db
        .into(_db.financialGoalsTable)
        .insertOnConflictUpdate(
          FinancialGoalsTableCompanion(
            id: Value(goal.id),
            pocketId: Value(goal.pocketId),
            name: Value(goal.name),
            description: Value(goal.description),
            targetAmount: Value(goal.targetAmount),
            deadline: Value(goal.deadline),
            status: Value(goal.status.dbValue),
            createdAt: Value(goal.createdAt),
            updatedAt: Value(goal.updatedAt),
            deletedAt: Value(goal.deletedAt),
          ),
        );
  }

  @override
  Future<void> softDelete(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(
      _db.financialGoalsTable,
    )..where((t) => t.id.equals(id))).write(
      FinancialGoalsTableCompanion(
        deletedAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<int> getContributed(String goalId) async {
    final rows = await (_db.select(
      _db.goalContributionsTable,
    )..where((t) => t.goalId.equals(goalId))).get();
    var total = 0;
    for (final row in rows) {
      total += row.amount;
    }
    return total;
  }

  @override
  Future<void> addContribution(GoalContribution contribution) async {
    _core.validateAmount(contribution.amount);
    final goal = await getById(contribution.goalId);
    if (goal == null || goal.deletedAt != null) {
      throw ArgumentError.value(
        contribution.goalId,
        'goalId',
        'goal does not exist',
      );
    }
    await _db
        .into(_db.goalContributionsTable)
        .insert(
          GoalContributionsTableCompanion(
            id: Value(contribution.id),
            goalId: Value(contribution.goalId),
            amount: Value(contribution.amount),
            referenceId: Value(contribution.referenceId),
            createdAt: Value(contribution.createdAt),
          ),
        );
  }
}
