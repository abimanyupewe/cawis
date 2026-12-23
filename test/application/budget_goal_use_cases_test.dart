import 'package:cawis/application/services/budget_summary.dart';
import 'package:cawis/application/services/goal_summary.dart';
import 'package:cawis/application/use_cases/account_use_cases.dart';
import 'package:cawis/application/use_cases/budget_use_cases.dart';
import 'package:cawis/application/use_cases/category_use_cases.dart';
import 'package:cawis/application/use_cases/goal_use_cases.dart';
import 'package:cawis/application/use_cases/pocket_use_cases.dart';
import 'package:cawis/application/use_cases/transaction_use_cases.dart';
import 'package:cawis/domain/enums/account_type.dart';
import 'package:cawis/domain/enums/category_type.dart';
import 'package:cawis/domain/enums/goal_status.dart';
import 'package:cawis/domain/enums/transaction_type.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/infrastructure/repositories/account_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/budget_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/category_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/financial_goal_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/pocket_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/transaction_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftAccountRepository accounts;
  late DriftCategoryRepository categories;
  late DriftTransactionRepository transactions;
  late DriftBudgetRepository budgets;
  late DriftFinancialGoalRepository goals;
  late DriftPocketRepository pockets;

  setUp(() {
    db = AppDatabase.memory();
    accounts = DriftAccountRepository(db);
    categories = DriftCategoryRepository(db);
    transactions = DriftTransactionRepository(db);
    budgets = DriftBudgetRepository(db);
    goals = DriftFinancialGoalRepository(db);
    pockets = DriftPocketRepository(db);
  });

  tearDown(() => db.close());

  test(
    'budget validates, tracks only matching expenses, allows overbudget',
    () async {
      final account = await CreateAccount(accounts)(
        name: 'BCA',
        accountType: AccountType.bank,
        initialBalance: 1000000,
      );
      final food = await CreateCategory(categories)(
        name: 'Food Test',
        type: CategoryType.expense,
      );
      final salary = await CreateCategory(categories)(
        name: 'Salary Test',
        type: CategoryType.income,
      );
      final createTx = CreateTransaction(transactions, accounts, categories);

      await createTx(
        accountId: account.id,
        categoryId: food.id,
        type: TransactionType.expense,
        amount: 80000,
        transactionDate: DateTime(2026, 12, 15),
      );
      await createTx(
        accountId: account.id,
        categoryId: food.id,
        type: TransactionType.expense,
        amount: 30000,
        transactionDate: DateTime(2026, 12, 20),
      );
      await createTx(
        accountId: account.id,
        categoryId: food.id,
        type: TransactionType.expense,
        amount: 50000,
        transactionDate: DateTime(2027, 1, 5),
      );
      await createTx(
        accountId: account.id,
        categoryId: salary.id,
        type: TransactionType.income,
        amount: 500000,
        transactionDate: DateTime(2026, 12, 10),
      );

      final createBudget = CreateBudget(budgets);
      final budget = await createBudget(
        categoryId: food.id,
        name: 'Food December',
        amount: 100000,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
      );

      final spent = await budgets.getSpent(budget.id);
      expect(spent, 110000);

      final progress = BudgetProgress(budget: budget, spent: spent);
      expect(progress.remaining, -10000);
      expect(progress.health, BudgetHealth.exceeded);
      expect(progress.usagePercent, 110);

      // Overbudget expense was still accepted.
      expect(await transactions.getAll(categoryId: food.id), hasLength(3));

      final warning = BudgetProgress(budget: budget, spent: 85000);
      expect(warning.health, BudgetHealth.warning);
      final safe = BudgetProgress(budget: budget, spent: 50000);
      expect(safe.health, BudgetHealth.safe);

      expect(
        () => createBudget(
          categoryId: food.id,
          amount: 0,
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 31),
        ),
        throwsArgumentError,
      );
      expect(
        () => createBudget(
          categoryId: food.id,
          amount: 10000,
          startDate: DateTime(2026, 12, 10),
          endDate: DateTime(2026, 12, 1),
        ),
        throwsArgumentError,
      );
      final incomeCategory = salary.id;
      expect(
        () => createBudget(
          categoryId: incomeCategory,
          amount: 10000,
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 31),
        ),
        throwsArgumentError,
      );

      final updated = await UpdateBudget(budgets)(
        budget,
        categoryId: food.id,
        name: '',
        amount: 200000,
        startDate: DateTime(2026, 12, 1),
        endDate: DateTime(2026, 12, 31),
      );
      expect(updated.amount, 200000);
      expect(updated.name, isNull);

      await DeleteBudget(budgets)(budget.id);
      expect(await budgets.getAll(), isEmpty);
    },
  );

  test(
    'goal contributions track progress and auto-complete at target',
    () async {
      final createGoal = CreateGoal(goals);
      final goal = await createGoal(
        name: '  Laptop  ',
        targetAmount: 100000,
        description: 'Work laptop',
      );
      expect(goal.name, 'Laptop');
      expect(goal.status, GoalStatus.active);

      expect(
        () => createGoal(name: ' ', targetAmount: 1000),
        throwsArgumentError,
      );
      expect(() => createGoal(name: 'X', targetAmount: 0), throwsArgumentError);

      final addContribution = AddGoalContribution(goals);
      await addContribution(goalId: goal.id, amount: 40000);
      expect(await goals.getContributed(goal.id), 40000);
      expect((await goals.getById(goal.id))!.status, GoalStatus.active);

      var progress = GoalProgress(
        goal: (await goals.getById(goal.id))!,
        contributed: await goals.getContributed(goal.id),
      );
      expect(progress.percent, 40);
      expect(progress.remaining, 60000);
      expect(progress.achieved, false);

      await addContribution(goalId: goal.id, amount: 60000);
      final completed = (await goals.getById(goal.id))!;
      expect(completed.status, GoalStatus.completed);
      progress = GoalProgress(goal: completed, contributed: 100000);
      expect(progress.achieved, true);
      expect(progress.effectiveStatus, GoalStatus.completed);

      expect(
        () => addContribution(goalId: 'missing', amount: 1000),
        throwsArgumentError,
      );
      expect(
        () => addContribution(goalId: goal.id, amount: 0),
        throwsArgumentError,
      );

      await ArchiveGoal(goals)(goal.id);
      expect(
        () => addContribution(goalId: goal.id, amount: 1000),
        throwsArgumentError,
      );
      expect((await goals.getById(goal.id))!.status, GoalStatus.archived);

      await DeleteGoal(goals)(goal.id);
      expect(await goals.getAll(), isEmpty);
    },
  );

  test('goal can link an existing pocket and rejects missing pocket', () async {
    final pocket = await CreatePocket(pockets)(name: 'Savings');
    final linked = await CreateGoal(goals)(
      name: 'Trip',
      targetAmount: 500000,
      pocketId: pocket.id,
    );
    expect(linked.pocketId, pocket.id);

    expect(
      () => CreateGoal(goals)(
        name: 'Bad',
        targetAmount: 1000,
        pocketId: 'missing-pocket',
      ),
      throwsArgumentError,
    );
  });
}
