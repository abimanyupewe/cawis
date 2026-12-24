import 'package:flutter/widgets.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/providers.dart';

/// Keeps the native splash visible until onboarding/security routing is known.
class BootstrapPage extends ConsumerStatefulWidget {
  const BootstrapPage({super.key});

  @override
  ConsumerState<BootstrapPage> createState() => _BootstrapPageState();
}

class _BootstrapPageState extends ConsumerState<BootstrapPage> {
  @override
  void initState() {
    super.initState();
    _routeNext();
  }

  Future<void> _routeNext() async {
    try {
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
    } finally {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => FlutterNativeSplash.remove(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(color: Color(0xFFFFFFFF), child: SizedBox.expand());
  }
}
