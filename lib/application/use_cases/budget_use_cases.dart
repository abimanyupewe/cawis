import '../../domain/contracts/budget_repository.dart';
import '../../domain/contracts/financial_core.dart';
import '../../domain/entities/budget.dart';
import 'account_use_cases.dart';

DateTime _startOfDayUtc(DateTime d) => DateTime(d.year, d.month, d.day).toUtc();

DateTime _endOfDayUtc(DateTime d) =>
    DateTime(d.year, d.month, d.day, 23, 59, 59, 999).toUtc();

class CreateBudget {
  CreateBudget(
    this._repository, {
    IdGenerator? idGenerator,
    FinancialCore? core,
  }) : _id = idGenerator ?? defaultIdGenerator,
       _core = core ?? const DartFinancialCore();

  final BudgetRepository _repository;
  final IdGenerator _id;
  final FinancialCore _core;

  Future<Budget> call({
    required String categoryId,
    String? name,
    required int amount,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final start = _startOfDayUtc(startDate);
    final end = _endOfDayUtc(endDate);
    _core.validateBudget(amount: amount, startDate: start, endDate: end);
    final now = DateTime.now().toUtc();
    final budget = Budget(
      id: _id(),
      categoryId: categoryId,
      name: _core.normalizeOptionalText(name),
      amount: amount,
      startDate: start,
      endDate: end,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.upsert(budget);
    return budget;
  }
}

class UpdateBudget {
  UpdateBudget(this._repository, {FinancialCore? core})
    : _core = core ?? const DartFinancialCore();

  final BudgetRepository _repository;
  final FinancialCore _core;

  Future<Budget> call(
    Budget existing, {
    required String categoryId,
    String? name,
    required int amount,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final start = _startOfDayUtc(startDate);
    final end = _endOfDayUtc(endDate);
    _core.validateBudget(amount: amount, startDate: start, endDate: end);
    final updated = Budget(
      id: existing.id,
      categoryId: categoryId,
      name: _core.normalizeOptionalText(name),
      amount: amount,
      startDate: start,
      endDate: end,
      createdAt: existing.createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: existing.deletedAt,
    );
    await _repository.upsert(updated);
    return updated;
  }
}

class DeleteBudget {
  DeleteBudget(this._repository);

  final BudgetRepository _repository;

  Future<void> call(String id) => _repository.softDelete(id);
}
