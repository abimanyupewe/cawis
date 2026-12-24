import 'dart:async';

import 'package:flutter/foundation.dart'
    show debugPrint, defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'application/services/notification_processor.dart';
import 'application/services/notification_parser.dart';
import 'core/di/use_case_providers.dart';
import 'infrastructure/notification/notification_platform.dart';
import 'presentation/state_providers.dart';
import 'infrastructure/rust/rust_finance.dart';

Future<void> main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await RustFinance.initialize();
  }
  runApp(const ProviderScope(child: CawisApp()));
}

class CawisApp extends ConsumerStatefulWidget {
  const CawisApp({super.key});

  @override
  ConsumerState<CawisApp> createState() => _CawisAppState();
}

class _CawisAppState extends ConsumerState<CawisApp>
    with WidgetsBindingObserver {
  bool _backgrounded = false;
  StreamSubscription? _notificationSubscription;
  Future<void> _notificationQueue = Future<void>.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (defaultTargetPlatform == TargetPlatform.android) {
      _notificationSubscription = ref.read(notificationEventsProvider).listen(
        (event) {
          _notificationQueue = _notificationQueue.then((_) async {
            await _processNotification(event);
          });
        },
        onError: (Object error) =>
            debugPrint('Notification listener channel failed: $error'),
      );
      unawaited(_drainPendingNotifications());
    }
  }

  Future<void> _drainPendingNotifications() async {
    try {
      final pending = await NotificationPlatform.drainPending();
      final acknowledged = <String>[];
      for (final event in pending) {
        await _notificationQueue;
        if (await _processNotification(event)) acknowledged.add(event.id);
      }
      await NotificationPlatform.ackPending(acknowledged);
    } catch (error) {
      debugPrint('Could not read pending notifications: $error');
    }
  }

  Future<bool> _processNotification(IncomingNotification event) async {
    try {
      final result = await ref
          .read(notificationProcessorProvider)
          .process(event);
      ref.invalidate(notificationReviewsProvider);
      if (result == NotificationProcessingResult.saved) {
        ref.invalidate(transactionsProvider);
        ref.invalidate(accountBalancesProvider);
        ref.invalidate(dashboardSummaryProvider);
        ref.invalidate(budgetProgressProvider);
      }
      return true;
    } catch (error) {
      debugPrint('Notification processing failed: $error');
      return false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _notificationSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgrounded = true;
    } else if (state == AppLifecycleState.resumed && _backgrounded) {
      _backgrounded = false;
      _lockIfNeeded();
    }
  }

  Future<void> _lockIfNeeded() async {
    final pinHash = await ref
        .read(appSettingsRepositoryProvider)
        .get('pin_hash');
    if (pinHash == null || pinHash.isEmpty) return;
    ref.read(appRouterProvider).go('/lock');
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'CAWIS',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      localizationsDelegates: FLocalizations.localizationsDelegates,
      supportedLocales: FLocalizations.supportedLocales,
      builder: (context, child) => FTheme(
        data: AppTheme.light(),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
