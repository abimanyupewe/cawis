import 'package:drift/drift.dart';

import '../../domain/contracts/category_repository.dart';
import '../../domain/entities/category.dart';
import '../../domain/enums/category_type.dart';
import '../database/app_database.dart';
import 'mappers.dart';

class DriftCategoryRepository implements CategoryRepository {
  DriftCategoryRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<Category>> getAll({
    CategoryType? type,
    bool includeDeleted = false,
  }) async {
    final query = _db.select(_db.categoriesTable)
      ..where((t) {
        var expr = includeDeleted ? const Constant(true) : t.deletedAt.isNull();
        if (type != null) expr = expr & t.type.equals(type.dbValue);
        return expr;
      })
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    return (await query.get()).map(categoryFromRow).toList();
  }

  @override
  Future<Category?> getById(String id) async {
    final row = await (_db.select(
      _db.categoriesTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : categoryFromRow(row);
  }

  @override
  Future<void> upsert(Category category) async {
    await _db
        .into(_db.categoriesTable)
        .insertOnConflictUpdate(
          CategoriesTableCompanion(
            id: Value(category.id),
            name: Value(category.name),
            type: Value(category.type.dbValue),
            icon: Value(category.icon),
            color: Value(category.color),
            isDefault: Value(category.isDefault),
            createdAt: Value(category.createdAt),
            updatedAt: Value(category.updatedAt),
            deletedAt: Value(category.deletedAt),
          ),
        );
  }

  @override
  Future<void> softDelete(String id) async {
    await (_db.update(
      _db.categoriesTable,
    )..where((t) => t.id.equals(id))).write(
      CategoriesTableCompanion(
        deletedAt: Value(DateTime.now().toUtc()),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }
}
