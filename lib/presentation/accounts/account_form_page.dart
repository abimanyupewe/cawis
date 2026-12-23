import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../domain/entities/account.dart';
import '../../domain/enums/account_type.dart';
import '../state_providers.dart';
import '../widgets/labels.dart';
import '../widgets/error_text.dart';

class AccountFormPage extends ConsumerStatefulWidget {
  const AccountFormPage({super.key, this.accountId});

  final String? accountId;

  @override
  ConsumerState<AccountFormPage> createState() => _AccountFormPageState();
}

class _AccountFormPageState extends ConsumerState<AccountFormPage> {
  final _name = TextEditingController();
  final _provider = TextEditingController();
  final _initialBalance = TextEditingController(text: '0');
  AccountType _type = AccountType.bank;
  Account? _existing;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _provider.dispose();
    _initialBalance.dispose();
    super.dispose();
  }

  void _initFrom(Account account) {
    _existing = account;
    _name.text = account.name;
    _provider.text = account.provider ?? '';
    _initialBalance.text = account.initialBalance.toString();
    _type = account.accountType;
    _initialized = true;
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final amount = int.tryParse(_initialBalance.text.trim());
      if (amount == null) {
        throw ArgumentError('Initial balance must be a whole number.');
      }
      if (_existing == null) {
        await ref.read(createAccountProvider)(
          name: _name.text,
          accountType: _type,
          provider: _provider.text,
          initialBalance: amount,
        );
      } else {
        await ref.read(updateAccountProvider)(
          _existing!,
          name: _name.text,
          accountType: _type,
          provider: _provider.text,
          initialBalance: amount,
        );
      }
      invalidateFinanceData(ref);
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
    if (widget.accountId != null && !_initialized) {
      final account = ref
          .watch(accountsProvider)
          .value
          ?.where((a) => a.id == widget.accountId)
          .firstOrNull;
      if (account != null) _initFrom(account);
    }

    return FScaffold(
      header: FHeader.nested(
        title: Text(_existing == null ? 'New Account' : 'Edit Account'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FTextField(
            control: FTextFieldControl.managed(controller: _name),
            label: const Text('Account name'),
            hint: 'e.g. BCA, GoPay',
          ),
          const SizedBox(height: 12),
          FSelect<AccountType>(
            items: {for (final t in AccountType.values) t.label: t},
            control: FSelectControl.managed(
              initial: _type,
              onChange: (value) {
                if (value != null) _type = value;
              },
            ),
            label: const Text('Account type'),
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _provider),
            label: const Text('Provider (optional)'),
            hint: 'e.g. Bank Central Asia',
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _initialBalance),
            label: const Text('Initial balance (Rupiah)'),
            hint: '0',
            keyboardType: const TextInputType.numberWithOptions(signed: false),
          ),
          const SizedBox(height: 16),
          ErrorText(_error),
          FButton(
            onPress: _saving ? null : _save,
            child: Text(_saving ? 'Saving...' : 'Save'),
          ),
        ],
      ),
    );
  }
}
