import 'package:cawis/core/di/providers.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/infrastructure/repositories/app_settings_repository_impl.dart';
import 'package:cawis/main.dart';
import 'package:cawis/presentation/state_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpApp(WidgetTester tester, AppDatabase db) async {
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
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('new user is routed to onboarding', (WidgetTester tester) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    await _pumpApp(tester, db);

    expect(find.text('Welcome to CAWIS'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('bootstrap navigates completed user to dashboard shell', (
    WidgetTester tester,
  ) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);
    await DriftAppSettingsRepository(db).set('onboarding_completed', 'true');

    await _pumpApp(tester, db);

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Total Balance'), findsOneWidget);
    expect(find.text('My Pockets'), findsOneWidget);
    expect(find.text('No transactions yet.'), findsOneWidget);
  });

  testWidgets('onboarding auto-advances and stops at the last slide', (
    WidgetTester tester,
  ) async {
    final db = AppDatabase.memory();
    addTearDown(db.close);

    await _pumpApp(tester, db);
    expect(find.text('Welcome to CAWIS'), findsOneWidget);

    for (final title in const [
      'Automatic Tracking',
      'Financial Insights',
      'Pockets & Goals',
      'Your Data, Your Control',
    ]) {
      await tester.pump(const Duration(seconds: 4));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(title), findsOneWidget);
    }

    await tester.pump(const Duration(seconds: 5));
    expect(find.text('Your Data, Your Control'), findsOneWidget);

    await tester.tap(find.text('Start Now'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
  });
}
