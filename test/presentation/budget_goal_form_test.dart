import 'package:cawis/core/di/providers.dart';
import 'package:cawis/core/theme/app_theme.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/presentation/budgets/budget_form_page.dart';
import 'package:cawis/presentation/goals/goal_form_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('budget form renders fields', (tester) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: FTheme(data: AppTheme.light(), child: const BudgetFormPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New Budget'), findsOneWidget);
    expect(find.text('Budget amount (Rupiah)'), findsOneWidget);
    expect(find.text('Expense category'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('goal form renders fields', (tester) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: FTheme(data: AppTheme.light(), child: const GoalFormPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New Goal'), findsOneWidget);
    expect(find.text('Target amount (Rupiah)'), findsOneWidget);
    expect(find.text('Linked pocket (optional)'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });
}
