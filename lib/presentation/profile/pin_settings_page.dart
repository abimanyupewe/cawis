import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/services/pin_hasher.dart';
import '../../core/di/providers.dart';
import '../state_providers.dart';
import '../widgets/common.dart';
import '../widgets/error_text.dart';

class PinSettingsPage extends ConsumerStatefulWidget {
  const PinSettingsPage({super.key});

  @override
  ConsumerState<PinSettingsPage> createState() => _PinSettingsPageState();
}

class _PinSettingsPageState extends ConsumerState<PinSettingsPage> {
  final _current = TextEditingController();
  final _newPin = TextEditingController();
  final _confirm = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _current.dispose();
    _newPin.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<bool> _verifyCurrent(String pin) async {
    final repository = ref.read(appSettingsRepositoryProvider);
    final hash = await repository.get('pin_hash');
    final salt = await repository.get('pin_salt');
    if (hash == null || salt == null) return false;
    return await PinHasher.verify(pin: pin, salt: salt, expectedHash: hash);
  }

  Future<void> _savePin({required bool configured}) async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (configured && !await _verifyCurrent(_current.text.trim())) {
        throw ArgumentError('Current PIN is incorrect.');
      }
      final newPin = _newPin.text.trim();
      if (!PinHasher.isValidPin(newPin)) {
        throw ArgumentError('PIN must be 4 to 6 digits.');
      }
      if (newPin != _confirm.text.trim()) {
        throw ArgumentError('PIN confirmation does not match.');
      }
      final repository = ref.read(appSettingsRepositoryProvider);
      final salt = PinHasher.generateSalt();
      await repository.set('pin_salt', salt);
      await repository.set('pin_hash', await PinHasher.hash(newPin, salt));
      ref.invalidate(securitySettingsProvider);
      if (mounted) {
        await showMessageDialog(
          context,
          title: 'PIN saved',
          message: 'Your PIN is stored as a salted hash.',
        );
        if (mounted) context.pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Invalid argument(s): ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _disablePin() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      if (!await _verifyCurrent(_current.text.trim())) {
        throw ArgumentError('Current PIN is incorrect.');
      }
      final repository = ref.read(appSettingsRepositoryProvider);
      await repository.set('pin_hash', null);
      await repository.set('pin_salt', null);
      await repository.set('biometric_enabled', 'false');
      ref.invalidate(securitySettingsProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Invalid argument(s): ', '');
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final configured =
        ref.watch(securitySettingsProvider).value?.pinEnabled ?? false;
    return FScaffold(
      header: FHeader.nested(
        title: Text(configured ? 'Change PIN' : 'Set PIN'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Text(
            'PIN must be 4 to 6 digits. It is protected with Argon2id and never stored as plaintext.',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 12),
          if (configured) ...[
            FTextField(
              control: FTextFieldControl.managed(controller: _current),
              label: const Text('Current PIN'),
              obscureText: true,
              keyboardType: const TextInputType.numberWithOptions(
                signed: false,
              ),
            ),
            const SizedBox(height: 12),
          ],
          FTextField(
            control: FTextFieldControl.managed(controller: _newPin),
            label: Text(configured ? 'New PIN' : 'PIN'),
            obscureText: true,
            keyboardType: const TextInputType.numberWithOptions(signed: false),
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _confirm),
            label: const Text('Confirm PIN'),
            obscureText: true,
            keyboardType: const TextInputType.numberWithOptions(signed: false),
          ),
          const SizedBox(height: 16),
          ErrorText(_error),
          FButton(
            onPress: _saving ? null : () => _savePin(configured: configured),
            child: Text(
              _saving ? 'Saving...' : (configured ? 'Change PIN' : 'Set PIN'),
            ),
          ),
          if (configured) ...[
            const SizedBox(height: 8),
            FButton(
              variant: .destructive,
              onPress: _saving ? null : _disablePin,
              child: const Text('Disable PIN'),
            ),
          ],
        ],
      ),
    );
  }
}
