import '../../domain/entities/account.dart';
import '../../domain/entities/app_setting.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/financial_goal.dart';
import '../../domain/entities/goal_contribution.dart';
import '../../domain/entities/notification_review.dart';
import '../../domain/entities/pocket.dart';
import '../../domain/entities/pocket_transaction.dart';
import '../../domain/entities/sync_metadata.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transfer_group.dart';
import '../../domain/enums/account_type.dart';
import '../../domain/enums/category_type.dart';
import '../../domain/enums/goal_status.dart';
import '../../domain/enums/notification_review_status.dart';
import '../../domain/enums/pocket_status.dart';
import '../../domain/enums/pocket_transaction_type.dart';
import '../../domain/enums/sync_status.dart';
import '../../domain/enums/transaction_source.dart';
import '../../domain/enums/transaction_type.dart';
import '../database/app_database.dart';

Account accountFromRow(AccountRow row) => Account(
  id: row.id,
  name: row.name,
  accountType: AccountType.fromDb(row.accountType),
  provider: row.provider,
  initialBalance: row.initialBalance,
  isArchived: row.isArchived,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
);

Category categoryFromRow(CategoryRow row) => Category(
  id: row.id,
  name: row.name,
  type: CategoryType.fromDb(row.type),
  icon: row.icon,
  color: row.color,
  isDefault: row.isDefault,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
);

Transaction transactionFromRow(TransactionRow row) => Transaction(
  id: row.id,
  accountId: row.accountId,
  categoryId: row.categoryId,
  type: TransactionType.fromDb(row.type),
  amount: row.amount,
  description: row.description,
  transactionDate: row.transactionDate,
  source: TransactionSource.fromDb(row.source),
  externalReference: row.externalReference,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
);

TransferGroup transferFromRow(TransferGroupRow row) => TransferGroup(
  id: row.id,
  sourceAccountId: row.sourceAccountId,
  destinationAccountId: row.destinationAccountId,
  amount: row.amount,
  transferDate: row.transferDate,
  note: row.note,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
);

Pocket pocketFromRow(PocketRow row) => Pocket(
  id: row.id,
  name: row.name,
  description: row.description,
  status: PocketStatus.fromDb(row.status),
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
);

PocketTransaction pocketTransactionFromRow(PocketTransactionRow row) =>
    PocketTransaction(
      id: row.id,
      pocketId: row.pocketId,
      type: PocketTransactionType.fromDb(row.type),
      amount: row.amount,
      referenceId: row.referenceId,
      createdAt: row.createdAt,
    );

Budget budgetFromRow(BudgetRow row) => Budget(
  id: row.id,
  categoryId: row.categoryId,
  name: row.name,
  amount: row.amount,
  startDate: row.startDate,
  endDate: row.endDate,
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
);

FinancialGoal financialGoalFromRow(FinancialGoalRow row) => FinancialGoal(
  id: row.id,
  pocketId: row.pocketId,
  name: row.name,
  description: row.description,
  targetAmount: row.targetAmount,
  deadline: row.deadline,
  status: GoalStatus.fromDb(row.status),
  createdAt: row.createdAt,
  updatedAt: row.updatedAt,
  deletedAt: row.deletedAt,
);

GoalContribution goalContributionFromRow(GoalContributionRow row) =>
    GoalContribution(
      id: row.id,
      goalId: row.goalId,
      amount: row.amount,
      referenceId: row.referenceId,
      createdAt: row.createdAt,
    );

NotificationReview notificationReviewFromRow(NotificationReviewRow row) =>
    NotificationReview(
      id: row.id,
      packageName: row.packageName,
      parsedAmount: row.parsedAmount,
      parsedType: row.parsedType == null
          ? null
          : TransactionType.fromDb(row.parsedType!),
      parsedAccount: row.parsedAccount,
      parsedDate: row.parsedDate,
      reviewStatus: NotificationReviewStatus.fromDb(row.reviewStatus),
      errorReason: row.errorReason,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );

SyncMetadata syncMetadataFromRow(SyncMetadataRow row) => SyncMetadata(
  id: row.id,
  entityType: row.entityType,
  entityId: row.entityId,
  syncStatus: SyncStatus.fromDb(row.syncStatus),
  syncedAt: row.syncedAt,
  updatedAt: row.updatedAt,
);

AppSetting appSettingFromRow(AppSettingRow row) =>
    AppSetting(key: row.key, value: row.value, updatedAt: row.updatedAt);
