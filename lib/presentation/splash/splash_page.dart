import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../core/assets.dart';
import '../../core/di/providers.dart';

/// Splash screen: logo only, then routes based on onboarding/security state.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 800), _routeNext);
  }

  Future<void> _routeNext() async {
    final settings = ref.read(appSettingsRepositoryProvider);
    final onboarding = await settings.get('onboarding_completed');
    final pinHash = await settings.get('pin_hash');
    if (!mounted) return;
    if (onboarding != 'true') {
      context.go('/onboarding');
    } else if (pinHash != null && pinHash.isNotEmpty) {
      context.go('/lock');
    } else {
      context.go('/dashboard');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      childPad: false,
      child: Center(child: Image.asset(Assets.logo, width: 160, height: 160)),
    );
  }
}
