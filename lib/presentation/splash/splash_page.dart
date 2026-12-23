import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../core/assets.dart';

/// Splash screen: logo only. Will route onward once onboarding/auth exists.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      childPad: false,
      child: Center(child: Image.asset(Assets.logo, width: 160, height: 160)),
    );
  }
}
