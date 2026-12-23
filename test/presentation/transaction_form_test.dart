import 'package:cawis/core/di/providers.dart';
import 'package:cawis/core/theme/app_theme.dart';
import 'package:cawis/domain/enums/transaction_type.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/presentation/transactions/transaction_form_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('transaction form renders fields and type', (tester) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: FTheme(
            data: AppTheme.light(),
            child: const TransactionFormPage(
              initialType: TransactionType.income,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New Transaction'), findsOneWidget);
    expect(find.text('Amount (Rupiah)'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });
}
