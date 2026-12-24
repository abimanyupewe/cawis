import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/di/providers.dart';
import '../../domain/enums/category_type.dart';
import '../../presentation/accounts/account_form_page.dart';
import '../../presentation/accounts/account_pages.dart';
import '../../presentation/budgets/budget_form_page.dart';
import '../../presentation/budgets/budgets_page.dart';
import '../../presentation/categories/categories_page.dart';
import '../../presentation/categories/category_form_page.dart';
import '../../presentation/dashboard/dashboard_page.dart';
import '../../presentation/onboarding/onboarding_page.dart';
import '../../presentation/notification/notification_review_edit_page.dart';
import '../../presentation/notification/notification_reviews_page.dart';
import '../../presentation/notification/notification_tracking_page.dart';
import '../../presentation/goals/goal_contribution_page.dart';
import '../../presentation/goals/goal_detail_page.dart';
import '../../presentation/goals/goal_form_page.dart';
import '../../presentation/goals/goals_page.dart';
import '../../presentation/pockets/pocket_action_page.dart';
import '../../presentation/pockets/pocket_form_page.dart';
import '../../presentation/pockets/pocket_pages.dart';
import '../../presentation/profile/lock_page.dart';
import '../../presentation/profile/pin_settings_page.dart';
import '../../presentation/profile/profile_page.dart';
import '../../presentation/profile/cloud_sync_page.dart';
import '../../presentation/reports/reports_page.dart';
import '../../presentation/shell/app_shell.dart';
import '../../presentation/splash/bootstrap_page.dart';
import '../../presentation/transactions/transaction_form_page.dart';
import '../../presentation/transactions/transactions_page.dart';
import '../../presentation/transactions/transfer_form_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    redirect: (context, state) async {
      if (state.uri.path == '/') return null;
      final settings = ref.read(appSettingsRepositoryProvider);
      final onboarding = await settings.get('onboarding_completed') == 'true';
      final pinHash = await settings.get('pin_hash');
      final path = state.uri.path;
      if (!onboarding && path != '/' && path != '/onboarding') {
        return '/onboarding';
      }
      if (onboarding && path == '/onboarding') return '/dashboard';
      if (onboarding &&
          pinHash != null &&
          pinHash.isNotEmpty &&
          path != '/' &&
          path != '/lock') {
        return '/lock';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const BootstrapPage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(path: '/lock', builder: (context, state) => const LockPage()),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/transactions',
            builder: (context, state) => const TransactionsPage(),
          ),
          GoRoute(
            path: '/pockets',
            builder: (context, state) => const PocketsPage(),
          ),
          GoRoute(
            path: '/goals',
            builder: (context, state) => const GoalsPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
          GoRoute(
            path: '/accounts',
            builder: (context, state) => const AccountListPage(),
          ),
          GoRoute(
            path: '/categories',
            builder: (context, state) => const CategoriesPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/transactions/new',
        builder: (context, state) => TransactionFormPage(
          initialType: state.uri.queryParameters['type'] == 'INCOME'
              ? CategoryType.income
              : CategoryType.expense,
        ),
      ),
      GoRoute(
        path: '/transactions/:id/edit',
        builder: (context, state) =>
            TransactionFormPage(transactionId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/transfer/new',
        builder: (context, state) => const TransferFormPage(),
      ),
      GoRoute(
        path: '/transfer/:id/edit',
        builder: (context, state) =>
            TransferFormPage(transferId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/accounts/new',
        builder: (context, state) => const AccountFormPage(),
      ),
      GoRoute(
        path: '/accounts/:id',
        builder: (context, state) =>
            AccountDetailPage(accountId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/accounts/:id/edit',
        builder: (context, state) =>
            AccountFormPage(accountId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/profile/pin',
        builder: (context, state) => const PinSettingsPage(),
      ),
      GoRoute(
        path: '/profile/sync',
        builder: (context, state) => const CloudSyncPage(),
      ),
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsPage(),
      ),
      GoRoute(
        path: '/tracking',
        builder: (context, state) => const NotificationTrackingPage(),
      ),
      GoRoute(
        path: '/tracking/reviews',
        builder: (context, state) => const NotificationReviewsPage(),
      ),
      GoRoute(
        path: '/tracking/reviews/:id',
        builder: (context, state) =>
            NotificationReviewEditPage(reviewId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pockets/new',
        builder: (context, state) => const PocketFormPage(),
      ),
      GoRoute(
        path: '/pockets/:id',
        builder: (context, state) =>
            PocketDetailPage(pocketId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/pockets/:id/edit',
        builder: (context, state) =>
            PocketFormPage(pocketId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/pockets/:id/allocate',
        builder: (context, state) => PocketActionPage(
          pocketId: state.pathParameters['id']!,
          mode: PocketActionMode.allocate,
        ),
      ),
      GoRoute(
        path: '/pockets/:id/withdraw',
        builder: (context, state) => PocketActionPage(
          pocketId: state.pathParameters['id']!,
          mode: PocketActionMode.withdraw,
        ),
      ),
      GoRoute(
        path: '/pockets/:id/move',
        builder: (context, state) => PocketActionPage(
          pocketId: state.pathParameters['id']!,
          mode: PocketActionMode.move,
        ),
      ),
      GoRoute(
        path: '/budgets',
        builder: (context, state) => const BudgetsPage(),
      ),
      GoRoute(
        path: '/budgets/new',
        builder: (context, state) => const BudgetFormPage(),
      ),
      GoRoute(
        path: '/budgets/:id/edit',
        builder: (context, state) =>
            BudgetFormPage(budgetId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/goals/new',
        builder: (context, state) => const GoalFormPage(),
      ),
      GoRoute(
        path: '/goals/:id',
        builder: (context, state) =>
            GoalDetailPage(goalId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/goals/:id/edit',
        builder: (context, state) =>
            GoalFormPage(goalId: state.pathParameters['id']),
      ),
      GoRoute(
        path: '/goals/:id/contribute',
        builder: (context, state) =>
            GoalContributionPage(goalId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/categories/new',
        builder: (context, state) => CategoryFormPage(
          initialType: state.uri.queryParameters['type'] == 'INCOME'
              ? CategoryType.income
              : CategoryType.expense,
        ),
      ),
      GoRoute(
        path: '/categories/:id/edit',
        builder: (context, state) =>
            CategoryFormPage(categoryId: state.pathParameters['id']),
      ),
    ],
  );
});
