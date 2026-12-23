import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import 'core/di/providers.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

void main() {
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
