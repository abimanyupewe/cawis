import '../../domain/entities/budget.dart';

enum BudgetHealth { safe, warning, exceeded }

class BudgetProgress {
  const BudgetProgress({required this.budget, required this.spent});

  final Budget budget;
  final int spent;

  int get remaining => budget.amount - spent;

  double get usage => spent / budget.amount;

  int get usagePercent => (usage * 100).round();

  BudgetHealth get health {
    if (spent > budget.amount) return BudgetHealth.exceeded;
    if (spent >= budget.amount * 0.8) return BudgetHealth.warning;
    return BudgetHealth.safe;
  }
}
