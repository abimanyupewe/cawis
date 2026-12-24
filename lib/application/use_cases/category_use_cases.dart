import '../../domain/contracts/category_repository.dart';
import '../../domain/contracts/financial_core.dart';
import '../../domain/contracts/transaction_repository.dart';
import '../../domain/entities/category.dart';
import '../../domain/enums/category_type.dart';
import 'account_use_cases.dart';

class CreateCategory {
  CreateCategory(
    this._repository, {
    IdGenerator? idGenerator,
    FinancialCore? core,
  }) : _id = idGenerator ?? defaultIdGenerator,
       _core = core ?? const DartFinancialCore();

  final CategoryRepository _repository;
  final IdGenerator _id;
  final FinancialCore _core;

  Future<Category> call({
    required String name,
    required CategoryType type,
    String? icon,
    String? color,
  }) async {
    final trimmed = _core.normalizeRequiredText(name);
    final now = DateTime.now().toUtc();
    final category = Category(
      id: _id(),
      name: trimmed,
      type: type,
      icon: icon,
      color: color,
      createdAt: now,
      updatedAt: now,
    );
    await _repository.upsert(category);
    return category;
  }
}

class UpdateCategory {
  UpdateCategory(this._repository, {FinancialCore? core})
    : _core = core ?? const DartFinancialCore();

  final CategoryRepository _repository;
  final FinancialCore _core;

  Future<Category> call(
    Category category, {
    required String name,
    String? icon,
    String? color,
  }) async {
    final trimmed = _core.normalizeRequiredText(name);
    final updated = category.copyWith(
      name: trimmed,
      icon: icon,
      color: color,
      updatedAt: DateTime.now().toUtc(),
    );
    await _repository.upsert(updated);
    return updated;
  }
}

class DeleteCategory {
  DeleteCategory(this._repository, this._transactions);

  final CategoryRepository _repository;
  final TransactionRepository _transactions;

  Future<void> call(String id) async {
    final used = await _transactions.getAll(categoryId: id);
    if (used.isNotEmpty) {
      throw ArgumentError(
        'Category is used by existing transactions and cannot be deleted.',
      );
    }
    await _repository.softDelete(id);
  }
}
