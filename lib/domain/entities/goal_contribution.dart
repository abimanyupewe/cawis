class GoalContribution {
  const GoalContribution({
    required this.id,
    required this.goalId,
    required this.amount,
    this.referenceId,
    required this.createdAt,
  });

  final String id;
  final String goalId;
  final int amount;
  final String? referenceId;
  final DateTime createdAt;
}
