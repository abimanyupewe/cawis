import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/contracts/financial_core.dart';
import '../../domain/contracts/account_repository.dart';
import '../../domain/contracts/app_settings_repository.dart';
import '../../domain/contracts/budget_repository.dart';
import '../../domain/contracts/category_repository.dart';
import '../../domain/contracts/financial_goal_repository.dart';
import '../../domain/contracts/notification_review_repository.dart';
import '../../domain/contracts/pocket_repository.dart';
import '../../domain/contracts/transaction_repository.dart';
import '../../domain/contracts/transfer_repository.dart';
import '../../infrastructure/database/app_database.dart';
import '../../infrastructure/repositories/account_repository_impl.dart';
import '../../infrastructure/repositories/app_settings_repository_impl.dart';
import '../../infrastructure/repositories/budget_repository_impl.dart';
import '../../infrastructure/repositories/category_repository_impl.dart';
import '../../infrastructure/repositories/financial_goal_repository_impl.dart';
import '../../infrastructure/repositories/notification_review_repository_impl.dart';
import '../../infrastructure/repositories/pocket_repository_impl.dart';
import '../../infrastructure/repositories/transaction_repository_impl.dart';
import '../../infrastructure/repositories/transfer_repository_impl.dart';
import '../../infrastructure/repositories/cloud_sync_service.dart';
import '../../infrastructure/rust/rust_finance.dart';

final financialCoreProvider = Provider<FinancialCore>(
  (ref) => const RustFinance(),
);

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.file();
  ref.onDispose(db.close);
  return db;
});

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => DriftAccountRepository(ref.watch(appDatabaseProvider)),
);
final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => DriftCategoryRepository(ref.watch(appDatabaseProvider)),
);
final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => DriftTransactionRepository(
    ref.watch(appDatabaseProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final transferRepositoryProvider = Provider<TransferRepository>(
  (ref) => DriftTransferRepository(
    ref.watch(appDatabaseProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final pocketRepositoryProvider = Provider<PocketRepository>(
  (ref) => DriftPocketRepository(
    ref.watch(appDatabaseProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => DriftBudgetRepository(
    ref.watch(appDatabaseProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final financialGoalRepositoryProvider = Provider<FinancialGoalRepository>(
  (ref) => DriftFinancialGoalRepository(
    ref.watch(appDatabaseProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final notificationReviewRepositoryProvider =
    Provider<NotificationReviewRepository>(
      (ref) =>
          DriftNotificationReviewRepository(ref.watch(appDatabaseProvider)),
    );
final appSettingsRepositoryProvider = Provider<AppSettingsRepository>(
  (ref) => DriftAppSettingsRepository(ref.watch(appDatabaseProvider)),
);
final cloudSyncServiceProvider = Provider<CloudSyncService>(
  (ref) => CloudSyncService(ref.watch(appDatabaseProvider)),
);
