import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/services/auth_validator.dart';
import '../../core/config/app_config.dart';
import '../../core/di/providers.dart';
import '../../core/errors/cloud_api_exception.dart';

class CloudSyncPage extends ConsumerStatefulWidget {
  const CloudSyncPage({super.key});

  @override
  ConsumerState<CloudSyncPage> createState() => _CloudSyncPageState();
}

class _CloudSyncPageState extends ConsumerState<CloudSyncPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _register = false;
  bool _busy = false;
  bool _enabled = false;
  bool _signedIn = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final service = ref.read(cloudSyncServiceProvider);
    final settings = ref.read(appSettingsRepositoryProvider);
    final email = await service.email;
    final enabled = await settings.get('cloud_sync_enabled') == 'true';
    if (!mounted) return;
    setState(() {
      _signedIn = email != null;
      _email.text = email ?? '';
      _enabled = enabled;
    });
  }

  Future<void> _run(
    Future<void> Function() action, {
    String Function(Object error)? describeError,
  }) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) {
        setState(() => _error = (describeError ?? _friendlyError)(e));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _friendlyError(Object error) {
    if (error is CloudApiException) return error.message;
    return error.toString().replaceFirst(
      RegExp(r'^(Exception|StateError): '),
      '',
    );
  }

  String _friendlyAuthError(Object error) {
    if (error is CloudApiException) {
      if (error.statusCode == 401) return 'Incorrect email or password.';
      if (error.statusCode == 409) {
        return 'An account with this email already exists.';
      }
    }
    return _friendlyError(error);
  }

  String? _validateAuth() {
    final emailError = AuthValidator.email(_email.text);
    if (emailError != null) return emailError;
    final passwordError = AuthValidator.password(_password.text);
    if (passwordError != null) return passwordError;
    if (_register) {
      return AuthValidator.confirmPassword(_password.text, _confirm.text);
    }
    return null;
  }

  void _submitAuth() {
    if (_busy) return;
    final error = _validateAuth();
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    _run(() async {
      await ref
          .read(cloudSyncServiceProvider)
          .authenticate(_email.text, _password.text, register: _register);
      _password.clear();
      _confirm.clear();
      await _load();
    }, describeError: _friendlyAuthError);
  }

  void _toggleMode() {
    setState(() {
      _register = !_register;
      _error = null;
      _password.clear();
      _confirm.clear();
    });
  }

  Future<void> _setEnabled(bool value) async {
    if (value && !_signedIn) return;
    await ref
        .read(appSettingsRepositoryProvider)
        .set('cloud_sync_enabled', value.toString());
    if (value) {
      for (final (table, type, softDelete) in const [
        ('accounts', 'account', true),
        ('categories', 'category', true),
        ('transfer_groups', 'transfer_group', true),
        ('transactions', 'transaction', true),
        ('pockets', 'pocket', true),
        ('pocket_transactions', 'pocket_transaction', false),
        ('budgets', 'budget', true),
        ('financial_goals', 'financial_goal', true),
        ('goal_contributions', 'goal_contribution', false),
      ]) {
        await ref
            .read(appDatabaseProvider)
            .customStatement(
              "INSERT INTO sync_metadata(id,entity_type,entity_id,sync_status,updated_at) SELECT '$type:'||id,'$type',id,CASE WHEN ${softDelete ? 'deleted_at IS NOT NULL' : '0'} THEN 'PENDING_DELETE' ELSE 'PENDING_SYNC' END,${softDelete ? 'updated_at' : 'created_at'} FROM $table WHERE 1 ON CONFLICT(entity_type,entity_id) DO NOTHING",
            );
      }
    }
    if (mounted) setState(() => _enabled = value);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FScaffold(
    header: FHeader(title: const Text('Cloud Sync')),
    child: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!AppConfig.enableSync)
          const FAlert(
            title: Text('Unavailable'),
            subtitle: Text(
              'Cloud Sync is disabled in this build. Your data stays on this device.',
            ),
          )
        else if (!_signedIn) ...[
          FTextField(
            control: FTextFieldControl.managed(controller: _email),
            label: const Text('Email'),
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
          ),
          const SizedBox(height: 12),
          FTextField.password(
            control: FTextFieldControl.managed(controller: _password),
            label: const Text('Password'),
            autofillHints: [
              if (_register)
                AutofillHints.newPassword
              else
                AutofillHints.password,
            ],
          ),
          if (_register) ...[
            const SizedBox(height: 12),
            FTextField.password(
              control: FTextFieldControl.managed(controller: _confirm),
              label: const Text('Confirm password'),
              autofillHints: const [AutofillHints.newPassword],
            ),
          ],
          const SizedBox(height: 12),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          FButton(
            onPress: _busy ? null : _submitAuth,
            child: Text(
              _busy
                  ? 'Please wait…'
                  : (_register ? 'Create account' : 'Sign in'),
            ),
          ),
          TextButton(
            onPressed: _busy ? null : _toggleMode,
            child: Text(
              _register
                  ? 'Already have an account? Sign in'
                  : 'New to CAWIS? Create account',
            ),
          ),
        ] else ...[
          Text('Signed in as ${_email.text}'),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Enable Cloud Sync'),
            subtitle: const Text(
              'Encrypted connection; local database remains encrypted on Android.',
            ),
            value: _enabled,
            onChanged: _busy ? null : _setEnabled,
          ),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: Colors.red)),
          FButton(
            onPress: !_enabled || _busy
                ? null
                : () => _run(() => ref.read(cloudSyncServiceProvider).sync()),
            child: Text(_busy ? 'Syncing…' : 'Sync now'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: !_enabled || _busy
                ? null
                : () => _run(
                    () => ref.read(cloudSyncServiceProvider).retryFailed(),
                  ),
            child: const Text('Retry failed items (use local values)'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _busy
                ? null
                : () => _run(() async {
                    await ref.read(cloudSyncServiceProvider).logout();
                    await ref
                        .read(appSettingsRepositoryProvider)
                        .set('cloud_sync_enabled', 'false');
                    _password.clear();
                    _confirm.clear();
                    if (mounted) {
                      setState(() {
                        _signedIn = false;
                        _enabled = false;
                        _error = null;
                      });
                    }
                  }),
            child: const Text('Sign out and remove cloud session'),
          ),
        ],
      ],
    ),
  );
}
