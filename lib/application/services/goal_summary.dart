import '../../domain/entities/financial_goal.dart';
import '../../domain/enums/goal_status.dart';

class GoalProgress {
  const GoalProgress({required this.goal, required this.contributed});

  final FinancialGoal goal;
  final int contributed;

  int get remaining =>
      goal.targetAmount - contributed < 0 ? 0 : goal.targetAmount - contributed;

  double get progress =>
      targetAmountSafe == 0 ? 0 : (contributed / targetAmountSafe).clamp(0, 1);

  int get percent => (progress * 100).round();

  int get targetAmountSafe => goal.targetAmount;

  bool get achieved => contributed >= goal.targetAmount;

  GoalStatus get effectiveStatus => goal.status == GoalStatus.archived
      ? GoalStatus.archived
      : achieved
      ? GoalStatus.completed
      : GoalStatus.active;
}
