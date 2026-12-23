import 'package:cawis/application/services/dashboard_summary.dart';
import 'package:cawis/application/use_cases/account_use_cases.dart';
import 'package:cawis/application/use_cases/pocket_use_cases.dart';
import 'package:cawis/application/use_cases/transaction_use_cases.dart';
import 'package:cawis/application/use_cases/transfer_use_cases.dart';
import 'package:cawis/core/di/providers.dart';
import 'package:cawis/domain/entities/transaction.dart';
import 'package:cawis/domain/enums/account_type.dart';
import 'package:cawis/domain/enums/transaction_source.dart';
import 'package:cawis/domain/enums/transaction_type.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/infrastructure/repositories/account_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/category_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/pocket_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/transaction_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/transfer_repository_impl.dart';
import 'package:cawis/presentation/state_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Transaction _tx({
  required String id,
  required TransactionType type,
  required int amount,
  required DateTime date,
  DateTime? deletedAt,
}) => Transaction(
  id: id,
  accountId: 'acc',
  type: type,
  amount: amount,
  transactionDate: date,
  source: TransactionSource.manual,
  createdAt: date,
  updatedAt: date,
  deletedAt: deletedAt,
);

void main() {
  test('incomeExpense sums period, ignores deleted and out-of-range', () {
    final result = DashboardCalculator.incomeExpense(
      transactions: [
        _tx(
          id: '1',
          type: TransactionType.income,
          amount: 100000,
          date: DateTime(2026, 12, 1),
        ),
        _tx(
          id: '2',
          type: TransactionType.expense,
          amount: 40000,
          date: DateTime(2026, 12, 15),
        ),
        _tx(
          id: '3',
          type: TransactionType.expense,
          amount: 5000,
          date: DateTime(2026, 12, 31),
          deletedAt: DateTime(2026, 12, 20),
        ),
        _tx(
          id: '4',
          type: TransactionType.income,
          amount: 7000,
          date: DateTime(2027, 1, 1),
        ),
      ],
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 31),
    );
    expect(result.income, 100000);
    expect(result.expense, 40000);
  });

  test(
    'dashboard summary excludes archived account and pockets from assets',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);

      final accounts = DriftAccountRepository(db);
      final categories = DriftCategoryRepository(db);
      final transactions = DriftTransactionRepository(db);
      final transfers = DriftTransferRepository(db);
      final pockets = DriftPocketRepository(db);
      final createAccount = CreateAccount(accounts);

      final active = await createAccount(
        name: 'BCA',
        accountType: AccountType.bank,
        initialBalance: 500000,
      );
      final archived = await createAccount(
        name: 'Old',
        accountType: AccountType.cash,
        initialBalance: 300000,
      );
      final other = await createAccount(
        name: 'Wallet',
        accountType: AccountType.eWallet,
        initialBalance: 100000,
      );
      await ArchiveAccount(accounts)(archived.id);

      await CreateTransaction(transactions, accounts, categories)(
        accountId: active.id,
        type: TransactionType.expense,
        amount: 50000,
        transactionDate: DateTime(2026, 12, 10),
      );
      await CreateTransaction(transactions, accounts, categories)(
        accountId: active.id,
        type: TransactionType.income,
        amount: 20000,
        transactionDate: DateTime(2026, 12, 11),
      );
      await CreateTransfer(transfers, accounts)(
        sourceAccountId: active.id,
        destinationAccountId: other.id,
        amount: 30000,
        transferDate: DateTime(2026, 12, 12),
      );
      final pocket = await CreatePocket(pockets)(name: 'Savings');
      await AllocateToPocket(pockets)(pocketId: pocket.id, amount: 90000);

      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(container.dispose);

      final summary = await container.read(dashboardSummaryProvider.future);
      // Active: 500000 - 50000 + 20000 - 30000 = 440000
      // Other: 100000 + 30000 = 130000
      expect(summary.totalBalance, 570000);
      expect(summary.pockets.single.balance, 90000);
      expect(summary.recentEntries, hasLength(3));
      expect(summary.recentEntries.first.date, DateTime(2026, 12, 12).toUtc());
    },
  );
}
