import 'package:drift/drift.dart';

import 'app_database.dart';

/// Deterministic IDs for default categories (see PRD 5.6).
const defaultExpenseCategories = [
  ('default_expense_food_beverage', 'Food & Beverage'),
  ('default_expense_transportation', 'Transportation'),
  ('default_expense_shopping', 'Shopping'),
  ('default_expense_bills', 'Bills'),
  ('default_expense_entertainment', 'Entertainment'),
  ('default_expense_health', 'Health'),
  ('default_expense_education', 'Education'),
  ('default_expense_others', 'Others'),
];

const defaultIncomeCategories = [
  ('default_income_salary', 'Salary'),
  ('default_income_business', 'Business'),
  ('default_income_freelance', 'Freelance'),
  ('default_income_gift', 'Gift'),
  ('default_income_others', 'Others'),
];

Future<void> seedDefaultCategories(AppDatabase db) async {
  final now = DateTime.now().toUtc();
  await db.batch((batch) {
    batch.insertAll(db.categoriesTable, [
      for (final (id, name) in defaultExpenseCategories)
        CategoriesTableCompanion.insert(
          id: id,
          name: name,
          type: 'EXPENSE',
          isDefault: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
      for (final (id, name) in defaultIncomeCategories)
        CategoriesTableCompanion.insert(
          id: id,
          name: name,
          type: 'INCOME',
          isDefault: const Value(true),
          createdAt: now,
          updatedAt: now,
        ),
    ]);
  });
}
