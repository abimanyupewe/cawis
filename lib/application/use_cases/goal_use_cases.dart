import '../../domain/contracts/financial_goal_repository.dart';
import '../../domain/entities/financial_goal.dart';
import '../../domain/entities/goal_contribution.dart';
import '../../domain/enums/goal_status.dart';
import '../../domain/services/financial_validators.dart';
import 'account_use_cases.dart';

class CreateGoal {
  CreateGoal(this._repository, {IdGenerator? idGenerator})
    : _id = idGenerator ?? defaultIdGenerator;

  final FinancialGoalRepository _repository;
  final IdGenerator _id;

  Future<FinancialGoal> call({
    required String name,
    required int targetAmount,
    DateTime? deadline,
    String? description,
    String? pocketId,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    FinancialValidators.goalTarget(targetAmount);
    final now = DateTime.now().toUtc();
    final goal = FinancialGoal(
      id: _id(),
      name: trimmed,
      description: description?.trim().isEmpty ?? true
          ? null
          : description!.trim(),
      targetAmount: targetAmount,
      deadline: deadline?.toUtc(),
      pocketId: pocketId,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.upsert(goal);
    return goal;
  }
}

class UpdateGoal {
  UpdateGoal(this._repository);

  final FinancialGoalRepository _repository;

  Future<FinancialGoal> call(
    FinancialGoal existing, {
    required String name,
    required int targetAmount,
    DateTime? deadline,
    String? description,
    String? pocketId,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'must not be empty');
    }
    FinancialValidators.goalTarget(targetAmount);
    final updated = FinancialGoal(
      id: existing.id,
      pocketId: pocketId,
      name: trimmed,
      description: description?.trim().isEmpty ?? true
          ? null
          : description!.trim(),
      targetAmount: targetAmount,
      deadline: deadline?.toUtc(),
      status: existing.status,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: existing.deletedAt,
    );
    await _repository.upsert(updated);
    return updated;
  }
}

class ArchiveGoal {
  ArchiveGoal(this._repository);

  final FinancialGoalRepository _repository;

  Future<void> call(String id) async {
    final goal = await _repository.getById(id);
    if (goal == null || goal.deletedAt != null) {
      throw ArgumentError.value(id, 'id', 'goal not found');
    }
    await _repository.upsert(
      FinancialGoal(
        id: goal.id,
        pocketId: goal.pocketId,
        name: goal.name,
        description: goal.description,
        targetAmount: goal.targetAmount,
        deadline: goal.deadline,
        status: GoalStatus.archived,
        createdAt: goal.createdAt,
        updatedAt: DateTime.now().toUtc(),
        deletedAt: goal.deletedAt,
      ),
    );
  }
}

class DeleteGoal {
  DeleteGoal(this._repository);

  final FinancialGoalRepository _repository;

  Future<void> call(String id) => _repository.softDelete(id);
}

class AddGoalContribution {
  AddGoalContribution(this._repository, {IdGenerator? idGenerator})
    : _id = idGenerator ?? defaultIdGenerator;

  final FinancialGoalRepository _repository;
  final IdGenerator _id;

  Future<void> call({required String goalId, required int amount}) async {
    FinancialValidators.amountPositive(amount);
    final goal = await _repository.getById(goalId);
    if (goal == null || goal.deletedAt != null) {
      throw ArgumentError.value(goalId, 'goalId', 'goal not found');
    }
    if (goal.status == GoalStatus.archived) {
      throw ArgumentError.value(goalId, 'goalId', 'goal is archived');
    }
    await _repository.addContribution(
      GoalContribution(
        id: _id(),
        goalId: goalId,
        amount: amount,
        createdAt: DateTime.now().toUtc(),
      ),
    );
    final contributed = await _repository.getContributed(goalId);
    if (contributed >= goal.targetAmount &&
        goal.status != GoalStatus.completed) {
      await _repository.upsert(
        FinancialGoal(
          id: goal.id,
          pocketId: goal.pocketId,
          name: goal.name,
          description: goal.description,
          targetAmount: goal.targetAmount,
          deadline: goal.deadline,
          status: GoalStatus.completed,
          createdAt: goal.createdAt,
          updatedAt: DateTime.now().toUtc(),
          deletedAt: goal.deletedAt,
        ),
      );
    }
  }
}
