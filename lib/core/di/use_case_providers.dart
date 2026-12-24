import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/use_cases/account_use_cases.dart';
import '../../application/use_cases/budget_use_cases.dart';
import '../../application/use_cases/category_use_cases.dart';
import '../../application/use_cases/goal_use_cases.dart';
import '../../application/use_cases/pocket_use_cases.dart';
import '../../application/use_cases/transaction_use_cases.dart';
import '../../application/use_cases/transfer_use_cases.dart';
import '../../application/services/notification_processor.dart';
import 'providers.dart';

final createAccountProvider = Provider<CreateAccount>(
  (ref) => CreateAccount(
    ref.watch(accountRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final updateAccountProvider = Provider<UpdateAccount>(
  (ref) => UpdateAccount(
    ref.watch(accountRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final archiveAccountProvider = Provider<ArchiveAccount>(
  (ref) => ArchiveAccount(ref.watch(accountRepositoryProvider)),
);

final createCategoryProvider = Provider<CreateCategory>(
  (ref) => CreateCategory(
    ref.watch(categoryRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final updateCategoryProvider = Provider<UpdateCategory>(
  (ref) => UpdateCategory(
    ref.watch(categoryRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final deleteCategoryProvider = Provider<DeleteCategory>(
  (ref) => DeleteCategory(
    ref.watch(categoryRepositoryProvider),
    ref.watch(transactionRepositoryProvider),
  ),
);

final createTransactionProvider = Provider<CreateTransaction>(
  (ref) => CreateTransaction(
    ref.watch(transactionRepositoryProvider),
    ref.watch(accountRepositoryProvider),
    ref.watch(categoryRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final notificationProcessorProvider = Provider<NotificationProcessor>(
  (ref) => NotificationProcessor(
    accounts: ref.watch(accountRepositoryProvider),
    transactions: ref.watch(transactionRepositoryProvider),
    reviews: ref.watch(notificationReviewRepositoryProvider),
    createTransaction: ref.watch(createTransactionProvider),
  ),
);
final updateTransactionProvider = Provider<UpdateTransaction>(
  (ref) => UpdateTransaction(
    ref.watch(transactionRepositoryProvider),
    ref.watch(accountRepositoryProvider),
    ref.watch(categoryRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final deleteTransactionProvider = Provider<DeleteTransaction>(
  (ref) => DeleteTransaction(ref.watch(transactionRepositoryProvider)),
);

final createTransferProvider = Provider<CreateTransfer>(
  (ref) => CreateTransfer(
    ref.watch(transferRepositoryProvider),
    ref.watch(accountRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final updateTransferProvider = Provider<UpdateTransfer>(
  (ref) => UpdateTransfer(
    ref.watch(transferRepositoryProvider),
    ref.watch(accountRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final deleteTransferProvider = Provider<DeleteTransfer>(
  (ref) => DeleteTransfer(ref.watch(transferRepositoryProvider)),
);

final createPocketProvider = Provider<CreatePocket>(
  (ref) => CreatePocket(
    ref.watch(pocketRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final updatePocketProvider = Provider<UpdatePocket>(
  (ref) => UpdatePocket(
    ref.watch(pocketRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final archivePocketProvider = Provider<ArchivePocket>(
  (ref) => ArchivePocket(ref.watch(pocketRepositoryProvider)),
);
final allocateToPocketProvider = Provider<AllocateToPocket>(
  (ref) => AllocateToPocket(ref.watch(pocketRepositoryProvider)),
);
final withdrawFromPocketProvider = Provider<WithdrawFromPocket>(
  (ref) => WithdrawFromPocket(ref.watch(pocketRepositoryProvider)),
);
final moveBetweenPocketsProvider = Provider<MoveBetweenPockets>(
  (ref) => MoveBetweenPockets(ref.watch(pocketRepositoryProvider)),
);

final createBudgetProvider = Provider<CreateBudget>(
  (ref) => CreateBudget(
    ref.watch(budgetRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final updateBudgetProvider = Provider<UpdateBudget>(
  (ref) => UpdateBudget(
    ref.watch(budgetRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final deleteBudgetProvider = Provider<DeleteBudget>(
  (ref) => DeleteBudget(ref.watch(budgetRepositoryProvider)),
);

final createGoalProvider = Provider<CreateGoal>(
  (ref) => CreateGoal(
    ref.watch(financialGoalRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final updateGoalProvider = Provider<UpdateGoal>(
  (ref) => UpdateGoal(
    ref.watch(financialGoalRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
final archiveGoalProvider = Provider<ArchiveGoal>(
  (ref) => ArchiveGoal(ref.watch(financialGoalRepositoryProvider)),
);
final deleteGoalProvider = Provider<DeleteGoal>(
  (ref) => DeleteGoal(ref.watch(financialGoalRepositoryProvider)),
);
final addGoalContributionProvider = Provider<AddGoalContribution>(
  (ref) => AddGoalContribution(
    ref.watch(financialGoalRepositoryProvider),
    core: ref.watch(financialCoreProvider),
  ),
);
