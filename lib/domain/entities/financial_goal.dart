import '../enums/goal_status.dart';

class FinancialGoal {
  const FinancialGoal({
    required this.id,
    this.pocketId,
    required this.name,
    this.description,
    required this.targetAmount,
    this.deadline,
    this.status = GoalStatus.active,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String? pocketId;
  final String name;
  final String? description;
  final int targetAmount;
  final DateTime? deadline;
  final GoalStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  FinancialGoal copyWith({
    String? pocketId,
    String? name,
    String? description,
    int? targetAmount,
    DateTime? deadline,
    GoalStatus? status,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) => FinancialGoal(
    id: id,
    pocketId: pocketId ?? this.pocketId,
    name: name ?? this.name,
    description: description ?? this.description,
    targetAmount: targetAmount ?? this.targetAmount,
    deadline: deadline ?? this.deadline,
    status: status ?? this.status,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt ?? this.deletedAt,
  );
}
