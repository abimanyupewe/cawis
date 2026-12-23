import 'package:cawis/core/di/providers.dart';
import 'package:cawis/core/theme/app_theme.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/presentation/pockets/pocket_form_page.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('pocket form renders fields', (tester) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp(
          home: FTheme(data: AppTheme.light(), child: const PocketFormPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('New Pocket'), findsOneWidget);
    expect(find.text('Pocket name'), findsOneWidget);
    expect(find.text('Description (optional)'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });
}
