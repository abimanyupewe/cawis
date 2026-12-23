import 'package:cawis/core/di/providers.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/infrastructure/repositories/app_settings_repository_impl.dart';
import 'package:cawis/main.dart';
import 'package:cawis/presentation/state_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('splash renders logo', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationEventsProvider.overrideWithValue(const Stream.empty()),
        ],
        child: const CawisApp(),
      ),
    );
    await tester.pump();

    expect(find.byType(Image), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('splash navigates to dashboard shell', (
    WidgetTester tester,
  ) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    await DriftAppSettingsRepository(db).set('onboarding_completed', 'true');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          notificationEventsProvider.overrideWithValue(const Stream.empty()),
        ],
        child: const CawisApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Total Balance'), findsOneWidget);
    expect(find.text('My Pockets'), findsOneWidget);
    expect(find.text('No transactions yet.'), findsOneWidget);
  });
}
