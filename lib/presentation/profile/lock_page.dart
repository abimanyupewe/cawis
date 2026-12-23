import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/services/pin_hasher.dart';
import '../../core/assets.dart';
import '../../core/di/providers.dart';
import '../state_providers.dart';
import '../widgets/error_text.dart';

class LockPage extends ConsumerStatefulWidget {
  const LockPage({super.key});

  @override
  ConsumerState<LockPage> createState() => _LockPageState();
}

class _LockPageState extends ConsumerState<LockPage> {
  final _pin = TextEditingController();
  String? _error;
  bool _checking = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  Future<void> _unlockWithPin() async {
    setState(() {
      _checking = true;
      _error = null;
    });
    final repository = ref.read(appSettingsRepositoryProvider);
    final hash = await repository.get('pin_hash');
    final salt = await repository.get('pin_salt');
    if (hash == null || salt == null) {
      if (mounted) context.go('/dashboard');
      return;
    }
    final ok = await PinHasher.verify(
      pin: _pin.text.trim(),
      salt: salt,
      expectedHash: hash,
    );
    if (mounted) {
      setState(() => _checking = false);
      if (ok) {
        if (PinHasher.needsRehash(hash)) {
          final salt = PinHasher.generateSalt();
          await repository.set('pin_salt', salt);
          await repository.set(
            'pin_hash',
            await PinHasher.hash(_pin.text.trim(), salt),
          );
        }
        if (!mounted) return;
        context.go('/dashboard');
      } else {
        setState(() => _error = 'Incorrect PIN.');
      }
    }
  }

  Future<void> _unlockWithBiometric() async {
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final auth = LocalAuthentication();
      final ok = await auth.authenticate(
        localizedReason: 'Authenticate to unlock CAWIS',
        biometricOnly: true,
      );
      if (!mounted) return;
      if (ok) {
        context.go('/dashboard');
      } else {
        setState(() => _error = 'Biometric authentication failed.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Biometric authentication is not available.');
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(securitySettingsProvider);
    return FScaffold(
      childPad: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(Assets.mascotSecure, height: 150),
              const SizedBox(height: 16),
              const Text(
                'CAWIS is locked',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                settings.value?.pinEnabled ?? true
                    ? 'Enter your PIN to continue.'
                    : 'No PIN is set.',
              ),
              const SizedBox(height: 16),
              FTextField(
                control: FTextFieldControl.managed(controller: _pin),
                label: const Text('PIN'),
                obscureText: true,
                keyboardType: const TextInputType.numberWithOptions(
                  signed: false,
                ),
              ),
              const SizedBox(height: 12),
              ErrorText(_error),
              FButton(
                onPress: _checking ? null : _unlockWithPin,
                child: const Text('Unlock'),
              ),
              if (settings.value?.biometricEnabled ?? false) ...[
                const SizedBox(height: 8),
                FButton(
                  variant: .outline,
                  onPress: _checking ? null : _unlockWithBiometric,
                  child: const Text('Unlock with biometrics'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
