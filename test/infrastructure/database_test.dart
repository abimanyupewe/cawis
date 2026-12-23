import 'package:cawis/domain/entities/account.dart';
import 'package:cawis/domain/entities/budget.dart';
import 'package:cawis/domain/entities/financial_goal.dart';
import 'package:cawis/domain/entities/goal_contribution.dart';
import 'package:cawis/domain/entities/pocket.dart';
import 'package:cawis/domain/entities/transaction.dart';
import 'package:cawis/domain/entities/transfer_group.dart';
import 'package:cawis/domain/enums/account_type.dart';
import 'package:cawis/domain/enums/category_type.dart';
import 'package:cawis/domain/enums/transaction_source.dart';
import 'package:cawis/domain/enums/transaction_type.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/infrastructure/repositories/account_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/app_settings_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/budget_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/category_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/financial_goal_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/pocket_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/transaction_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/transfer_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftAccountRepository accounts;
  late DriftCategoryRepository categories;
  late DriftTransactionRepository transactions;
  late DriftTransferRepository transfers;
  late DriftPocketRepository pockets;
  late DriftBudgetRepository budgets;
  late DriftFinancialGoalRepository goals;
  late DriftAppSettingsRepository settings;

  final now = DateTime.utc(2026, 1, 10, 8);

  setUp(() {
    db = AppDatabase.memory();
    accounts = DriftAccountRepository(db);
    categories = DriftCategoryRepository(db);
    transactions = DriftTransactionRepository(db);
    transfers = DriftTransferRepository(db);
    pockets = DriftPocketRepository(db);
    budgets = DriftBudgetRepository(db);
    goals = DriftFinancialGoalRepository(db);
    settings = DriftAppSettingsRepository(db);
  });

  tearDown(() => db.close());

  Account account(String id, String name, int initial) => Account(
    id: id,
    name: name,
    accountType: AccountType.bank,
    initialBalance: initial,
    createdAt: now,
    updatedAt: now,
  );

  Transaction tx({
    required String id,
    required String accountId,
    required TransactionType type,
    required int amount,
    String? categoryId,
    DateTime? date,
  }) => Transaction(
    id: id,
    accountId: accountId,
    categoryId: categoryId,
    type: type,
    amount: amount,
    transactionDate: date ?? now,
    source: TransactionSource.manual,
    createdAt: now,
    updatedAt: now,
  );

  test('seeds default categories once on create', () async {
    final all = await categories.getAll();
    expect(all, hasLength(13));
    expect(all.where((c) => c.type == CategoryType.expense), hasLength(8));
    expect(all.where((c) => c.type == CategoryType.income), hasLength(5));
    expect(all.every((c) => c.isDefault), isTrue);
  });

  test(
    'account balance reflects income, expense, transfer, and deletion',
    () async {
      await accounts.upsert(account('a', 'BCA', 100000));
      await accounts.upsert(account('b', 'Cash', 50000));

      await transactions.upsert(
        tx(
          id: 't1',
          accountId: 'a',
          type: TransactionType.income,
          amount: 20000,
        ),
      );
      await transactions.upsert(
        tx(
          id: 't2',
          accountId: 'a',
          type: TransactionType.expense,
          amount: 30000,
        ),
      );
      await transfers.create(
        TransferGroup(
          id: 'tr1',
          sourceAccountId: 'a',
          destinationAccountId: 'b',
          amount: 40000,
          transferDate: now,
          createdAt: now,
          updatedAt: now,
        ),
      );

      expect(await accounts.getBalance('a'), 50000);
      expect(await accounts.getBalance('b'), 90000);
      expect(await accounts.getAllBalances(), {'a': 50000, 'b': 90000});

      await transactions.softDelete('t2');
      expect(await accounts.getBalance('a'), 80000);

      await transfers.softDelete('tr1');
      expect(await accounts.getBalance('a'), 120000);
      expect(await accounts.getBalance('b'), 50000);
    },
  );

  test('transfer validates accounts and amount', () async {
    await accounts.upsert(account('a', 'BCA', 100000));
    await accounts.upsert(account('b', 'Cash', 50000));

    expect(
      () => transfers.create(
        TransferGroup(
          id: 'bad1',
          sourceAccountId: 'a',
          destinationAccountId: 'a',
          amount: 1000,
          transferDate: now,
          createdAt: now,
          updatedAt: now,
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => transfers.create(
        TransferGroup(
          id: 'bad2',
          sourceAccountId: 'a',
          destinationAccountId: 'missing',
          amount: 1000,
          transferDate: now,
          createdAt: now,
          updatedAt: now,
        ),
      ),
      throwsArgumentError,
    );
  });

  test(
    'pocket allocation, withdrawal, and move keep balances consistent',
    () async {
      for (final id in ['p1', 'p2']) {
        await pockets.upsert(
          Pocket(id: id, name: id, createdAt: now, updatedAt: now),
        );
      }

      await pockets.allocate(id: 'x1', pocketId: 'p1', amount: 100000);
      await pockets.withdraw(id: 'x2', pocketId: 'p1', amount: 20000);
      expect(await pockets.getBalance('p1'), 80000);

      expect(
        () => pockets.withdraw(id: 'x3', pocketId: 'p1', amount: 90000),
        throwsArgumentError,
      );

      await pockets.move(
        outId: 'm1',
        inId: 'm2',
        sourcePocketId: 'p1',
        destinationPocketId: 'p2',
        amount: 30000,
      );
      expect(await pockets.getBalance('p1'), 50000);
      expect(await pockets.getBalance('p2'), 30000);

      final p1History = await pockets.getHistory('p1');
      final p2History = await pockets.getHistory('p2');
      expect(p1History.last.referenceId, 'm1');
      expect(p2History.first.referenceId, 'm1');
    },
  );

  test(
    'budget requires expense category and computes spent in range',
    () async {
      await accounts.upsert(account('a', 'BCA', 1000000));
      final foodId = (await categories.getAll(type: CategoryType.expense))
          .firstWhere((c) => c.name == 'Food & Beverage')
          .id;

      await budgets.upsert(
        Budget(
          id: 'b1',
          categoryId: foodId,
          amount: 500000,
          startDate: DateTime.utc(2026, 1, 1),
          endDate: DateTime.utc(2026, 1, 31),
          createdAt: now,
          updatedAt: now,
        ),
      );

      await transactions.upsert(
        tx(
          id: 't1',
          accountId: 'a',
          categoryId: foodId,
          type: TransactionType.expense,
          amount: 200000,
          date: DateTime.utc(2026, 1, 15),
        ),
      );
      await transactions.upsert(
        tx(
          id: 't2',
          accountId: 'a',
          categoryId: foodId,
          type: TransactionType.expense,
          amount: 100000,
          date: DateTime.utc(2026, 2, 1),
        ),
      );

      expect(await budgets.getSpent('b1'), 200000);

      final incomeCategory = (await categories.getAll(
        type: CategoryType.income,
      )).first;
      expect(
        () => budgets.upsert(
          Budget(
            id: 'b2',
            categoryId: incomeCategory.id,
            amount: 100000,
            startDate: DateTime.utc(2026, 1, 1),
            endDate: DateTime.utc(2026, 1, 31),
            createdAt: now,
            updatedAt: now,
          ),
        ),
        throwsArgumentError,
      );
    },
  );

  test('goal contributions accumulate and validate', () async {
    await goals.upsert(
      FinancialGoal(
        id: 'g1',
        name: 'Emergency',
        targetAmount: 1000000,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await goals.addContribution(
      GoalContribution(id: 'c1', goalId: 'g1', amount: 250000, createdAt: now),
    );
    await goals.addContribution(
      GoalContribution(id: 'c2', goalId: 'g1', amount: 100000, createdAt: now),
    );

    expect(await goals.getContributed('g1'), 350000);

    expect(
      () => goals.addContribution(
        GoalContribution(
          id: 'c3',
          goalId: 'missing',
          amount: 1000,
          createdAt: now,
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => goals.upsert(
        FinancialGoal(
          id: 'g2',
          pocketId: 'missing',
          name: 'Bad',
          targetAmount: 1000,
          createdAt: now,
          updatedAt: now,
        ),
      ),
      throwsArgumentError,
    );
  });

  test('app settings get, set, and list', () async {
    expect(await settings.get('onboarding_completed'), isNull);
    await settings.set('onboarding_completed', 'true');
    expect(await settings.get('onboarding_completed'), 'true');
    expect((await settings.getAll()).single.key, 'onboarding_completed');
  });

  test('category soft delete excludes it from default listing', () async {
    await categories.softDelete('default_expense_food_beverage');
    final active = await categories.getAll(type: CategoryType.expense);
    expect(active, hasLength(7));
    final all = await categories.getAll(
      type: CategoryType.expense,
      includeDeleted: true,
    );
    expect(all, hasLength(8));
  });

  test('database enforces amount > 0 on transactions', () async {
    await accounts.upsert(account('a', 'BCA', 0));
    expect(
      () => transactions.upsert(
        tx(id: 't1', accountId: 'a', type: TransactionType.expense, amount: 0),
      ),
      throwsA(anything),
    );
  });
}
