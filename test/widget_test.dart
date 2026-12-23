import 'package:cawis/core/di/providers.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/main.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash renders logo', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: CawisApp()));
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('splash navigates to dashboard shell', (
    WidgetTester tester,
  ) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const CawisApp(),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Total Balance'), findsOneWidget);
    expect(find.text('My Pockets'), findsOneWidget);
    expect(find.text('No transactions yet.'), findsOneWidget);
  });
}
