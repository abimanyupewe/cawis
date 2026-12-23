import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/services/budget_summary.dart';
import '../application/services/dashboard_summary.dart';
import '../application/services/goal_summary.dart';
import '../application/services/security_settings.dart';
import '../application/services/notification_parser.dart';
import '../core/di/providers.dart';
import '../domain/entities/account.dart';
import '../domain/entities/budget.dart';
import '../domain/entities/category.dart';
import '../domain/entities/financial_goal.dart';
import '../domain/entities/pocket.dart';
import '../domain/entities/pocket_transaction.dart';
import '../domain/entities/notification_review.dart';
import '../domain/entities/transaction.dart';
import '../domain/entities/transfer_group.dart';
import '../domain/services/finance_calculator.dart';
import '../domain/enums/notification_review_status.dart';
import '../infrastructure/notification/notification_platform.dart';

final accountsProvider = FutureProvider<List<Account>>(
  (ref) => ref.watch(accountRepositoryProvider).getAll(includeArchived: true),
);

final accountBalancesProvider = FutureProvider<Map<String, int>>(
  (ref) => ref.watch(accountRepositoryProvider).getAllBalances(),
);

final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).getAll(),
);

final transactionsProvider = FutureProvider<List<Transaction>>(
  (ref) => ref.watch(transactionRepositoryProvider).getAll(),
);

final transfersProvider = FutureProvider<List<TransferGroup>>(
  (ref) => ref.watch(transferRepositoryProvider).getAll(),
);

final pocketsProvider = FutureProvider<List<Pocket>>(
  (ref) => ref.watch(pocketRepositoryProvider).getAll(includeArchived: true),
);

final pocketBalancesProvider = FutureProvider<Map<String, int>>((ref) async {
  final repository = ref.watch(pocketRepositoryProvider);
  final pockets = await ref.watch(pocketsProvider.future);
  return {
    for (final pocket in pockets)
      pocket.id: await repository.getBalance(pocket.id),
  };
});

final pocketHistoryProvider =
    FutureProvider.family<List<PocketTransaction>, String>(
      (ref, pocketId) =>
          ref.watch(pocketRepositoryProvider).getHistory(pocketId),
    );

final budgetProgressProvider = FutureProvider<List<BudgetProgress>>((
  ref,
) async {
  final repository = ref.watch(budgetRepositoryProvider);
  final budgets = await ref.watch(budgetsProvider.future);
  return [
    for (final budget in budgets)
      BudgetProgress(
        budget: budget,
        spent: await repository.getSpent(budget.id),
      ),
  ];
});

final goalProgressProvider = FutureProvider<List<GoalProgress>>((ref) async {
  final repository = ref.watch(financialGoalRepositoryProvider);
  final goals = await ref.watch(goalsProvider.future);
  return [
    for (final goal in goals)
      GoalProgress(
        goal: goal,
        contributed: await repository.getContributed(goal.id),
      ),
  ];
});

final budgetsProvider = FutureProvider<List<Budget>>(
  (ref) => ref.watch(budgetRepositoryProvider).getAll(),
);

final goalsProvider = FutureProvider<List<FinancialGoal>>(
  (ref) =>
      ref.watch(financialGoalRepositoryProvider).getAll(includeArchived: true),
);

final notificationReviewsProvider = FutureProvider<List<NotificationReview>>(
  (ref) => ref
      .watch(notificationReviewRepositoryProvider)
      .getAll(status: NotificationReviewStatus.pending),
);

final notificationEventsProvider = Provider<Stream<IncomingNotification>>(
  (ref) => NotificationPlatform.notifications,
);

final securitySettingsProvider = FutureProvider<SecuritySettings>((ref) async {
  final repository = ref.watch(appSettingsRepositoryProvider);
  final onboarding = await repository.get('onboarding_completed');
  final pinHash = await repository.get('pin_hash');
  final biometric = await repository.get('biometric_enabled');
  return SecuritySettings(
    onboardingCompleted: onboarding == 'true',
    pinEnabled: pinHash != null && pinHash.isNotEmpty,
    biometricEnabled: biometric == 'true',
  );
});

final hideBalanceProvider = FutureProvider<bool>(
  (ref) async =>
      await ref.watch(appSettingsRepositoryProvider).get('hide_balance') ==
      'true',
);

final dashboardSummaryProvider = FutureProvider<DashboardSummary>((ref) async {
  final accounts = await ref.watch(accountsProvider.future);
  final balances = await ref.watch(accountBalancesProvider.future);
  final pockets = await ref.watch(pocketsProvider.future);
  final pocketBalances = await ref.watch(pocketBalancesProvider.future);
  final transactions = await ref.watch(transactionsProvider.future);
  final transfers = await ref.watch(transfersProvider.future);

  final activeAccountIds = accounts
      .where((a) => !a.isArchived && a.deletedAt == null)
      .map((a) => a.id)
      .toList();

  final entries = <DashboardEntry>[
    for (final t in transactions) DashboardEntry.transaction(t),
    for (final tr in transfers) DashboardEntry.transfer(tr),
  ]..sort((a, b) => b.date.compareTo(a.date));

  return DashboardSummary(
    totalBalance: FinanceCalculator.totalAssets(
      accountIds: activeAccountIds,
      balances: balances,
    ),
    pockets: [
      for (final pocket in pockets)
        PocketBalance(pocket: pocket, balance: pocketBalances[pocket.id] ?? 0),
    ],
    recentEntries: entries.take(5).toList(),
  );
});

void invalidateFinanceData(WidgetRef ref) {
  ref.invalidate(accountsProvider);
  ref.invalidate(accountBalancesProvider);
  ref.invalidate(pocketsProvider);
  ref.invalidate(pocketBalancesProvider);
  ref.invalidate(pocketHistoryProvider);
  ref.invalidate(dashboardSummaryProvider);
  ref.invalidate(budgetsProvider);
  ref.invalidate(budgetProgressProvider);
  ref.invalidate(goalsProvider);
  ref.invalidate(goalProgressProvider);
  ref.invalidate(categoriesProvider);
  ref.invalidate(transactionsProvider);
  ref.invalidate(transfersProvider);
}
