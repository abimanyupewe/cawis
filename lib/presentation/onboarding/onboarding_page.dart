import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/assets.dart';
import '../../core/di/providers.dart';
import '../state_providers.dart';

class _Slide {
  const _Slide({
    required this.title,
    required this.description,
    required this.asset,
    required this.background,
  });

  final String title;
  final String description;
  final String asset;
  final Color background;
}

const _coral = Color(0xFFFF6548);
const _plum = Color(0xFF351044);

const _slides = [
  _Slide(
    title: 'Welcome to CAWIS',
    description: 'Manage your daily finances easily and in an organized way.',
    asset: Assets.mascotGreeting,
    background: _coral,
  ),
  _Slide(
    title: 'Automatic Tracking',
    description: 'Transactions are recorded automatically from bank and e-wallet notifications.',
    asset: Assets.mascotNotification,
    background: _plum,
  ),
  _Slide(
    title: 'Financial Insights',
    description: 'Monitor income and expenses in one clear view.',
    asset: Assets.mascotChart,
    background: _coral,
  ),
  _Slide(
    title: 'Pockets & Goals',
    description: 'Allocate your money and reach your financial targets.',
    asset: Assets.mascotPocket,
    background: _plum,
  ),
  _Slide(
    title: 'Your Data, Your Control',
    description: 'Data is stored locally with an optional cloud sync.',
    asset: Assets.mascotSecure,
    background: _coral,
  ),
];

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage>
    with WidgetsBindingObserver {
  static const _autoAdvanceDelay = Duration(seconds: 4);
  final _controller = PageController();
  Timer? _autoAdvance;
  int _index = 0;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleAutoAdvance();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoAdvance?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _scheduleAutoAdvance();
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _autoAdvance?.cancel();
    }
  }

  void _scheduleAutoAdvance() {
    _autoAdvance?.cancel();
    if (!mounted || _index >= _slides.length - 1) return;
    _autoAdvance = Timer(_autoAdvanceDelay, _next);
  }

  Future<void> _finish() async {
    if (_finishing) return;
    _finishing = true;
    _autoAdvance?.cancel();
    await ref
        .read(appSettingsRepositoryProvider)
        .set('onboarding_completed', 'true');
    ref.invalidate(securitySettingsProvider);
    if (mounted) context.go('/dashboard');
  }

  void _next() {
    if (_index == _slides.length - 1) {
      _finish();
      return;
    }
    _autoAdvance?.cancel();
    if (!_controller.hasClients) return;
    _controller.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      childPad: false,
      child: PageView.builder(
        controller: _controller,
        itemCount: _slides.length,
        onPageChanged: (i) {
          setState(() => _index = i);
          _scheduleAutoAdvance();
        },
        itemBuilder: (context, i) {
          final slide = _slides[i];
          return ColoredBox(
            color: slide.background,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: i < _slides.length - 1
                          ? GestureDetector(
                              onTap: _finish,
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Text(
                                  'Skip',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox(height: 36),
                    ),
                    const Spacer(),
                    Image.asset(slide.asset, height: 220),
                    const SizedBox(height: 32),
                    Text(
                      slide.title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      slide.description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: 6,
                            children: [
                              for (var j = 0; j < _slides.length; j++)
                                Container(
                                  width: j == _index ? 20 : 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: j == _index
                                        ? Colors.white
                                        : Colors.white38,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        FButton(
                          onPress: _next,
                          child: Text(
                            i == _slides.length - 1 ? 'Start Now' : 'Next',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
