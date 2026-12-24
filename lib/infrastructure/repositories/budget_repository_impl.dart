import 'package:drift/drift.dart';

import '../../domain/contracts/budget_repository.dart';
import '../../domain/contracts/financial_core.dart';
import '../../domain/entities/budget.dart';
import '../../domain/enums/category_type.dart';
import '../database/app_database.dart';
import '../rust/rust_finance.dart';
import 'mappers.dart';

class DriftBudgetRepository implements BudgetRepository {
  DriftBudgetRepository(this._db, {FinancialCore? core})
    : _core = core ?? const DartFinancialCore();

  final AppDatabase _db;
  final FinancialCore _core;

  @override
  Future<List<Budget>> getAll({
    String? categoryId,
    bool includeDeleted = false,
  }) async {
    final query = _db.select(_db.budgetsTable)
      ..where((t) {
        var expr = includeDeleted ? const Constant(true) : t.deletedAt.isNull();
        if (categoryId != null) expr = expr & t.categoryId.equals(categoryId);
        return expr;
      })
      ..orderBy([(t) => OrderingTerm.desc(t.startDate)]);
    return (await query.get()).map(budgetFromRow).toList();
  }

  @override
  Future<Budget?> getById(String id) async {
    final row = await (_db.select(
      _db.budgetsTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : budgetFromRow(row);
  }

  @override
  Future<void> upsert(Budget budget) async {
    _core.validateBudget(
      amount: budget.amount,
      startDate: budget.startDate,
      endDate: budget.endDate,
    );
    final category = await (_db.select(
      _db.categoriesTable,
    )..where((t) => t.id.equals(budget.categoryId))).getSingleOrNull();
    if (category == null ||
        category.deletedAt != null ||
        category.type != CategoryType.expense.dbValue) {
      throw ArgumentError.value(
        budget.categoryId,
        'categoryId',
        'budget requires an active EXPENSE category',
      );
    }
    await _db
        .into(_db.budgetsTable)
        .insertOnConflictUpdate(
          BudgetsTableCompanion(
            id: Value(budget.id),
            categoryId: Value(budget.categoryId),
            name: Value(budget.name),
            amount: Value(budget.amount),
            startDate: Value(budget.startDate),
            endDate: Value(budget.endDate),
            createdAt: Value(budget.createdAt),
            updatedAt: Value(budget.updatedAt),
            deletedAt: Value(budget.deletedAt),
          ),
        );
  }

  @override
  Future<void> softDelete(String id) async {
    final now = DateTime.now().toUtc();
    await (_db.update(_db.budgetsTable)..where((t) => t.id.equals(id))).write(
      BudgetsTableCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }

  @override
  Future<int> getSpent(String budgetId) async {
    final budget = await getById(budgetId);
    if (budget == null || budget.deletedAt != null) return 0;
    final transactions =
        await (_db.select(_db.transactionsTable)..where(
              (t) =>
                  t.categoryId.equals(budget.categoryId) &
                  t.type.equals(CategoryType.expense.dbValue),
            ))
            .get();
    return RustFinance.budgetSpent(
      budget: budget,
      transactions: transactions.map(transactionFromRow),
    );
  }
}
