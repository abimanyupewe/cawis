import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/enums/category_type.dart';
import '../../presentation/accounts/account_form_page.dart';
import '../../presentation/accounts/account_pages.dart';
import '../../presentation/categories/categories_page.dart';
import '../../presentation/categories/category_form_page.dart';
import '../../presentation/shell/app_shell.dart';
import '../../presentation/splash/splash_page.dart';
import '../../presentation/transactions/transaction_form_page.dart';
import '../../presentation/transactions/transactions_page.dart';
import '../../presentation/transactions/transfer_form_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/transactions',
            builder: (context, state) => const TransactionsPage(),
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
