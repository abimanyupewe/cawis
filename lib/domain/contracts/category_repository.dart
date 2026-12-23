import '../entities/category.dart';
import '../enums/category_type.dart';

abstract interface class CategoryRepository {
  Future<List<Category>> getAll({
    CategoryType? type,
    bool includeDeleted = false,
  });
  Future<Category?> getById(String id);
  Future<void> upsert(Category category);
  Future<void> softDelete(String id);
}
