import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/enums/transaction_type.dart';
import '../state_providers.dart';
import '../widgets/common.dart';
import '../widgets/error_text.dart';
import '../widgets/labels.dart';

class TransactionFormPage extends ConsumerStatefulWidget {
  const TransactionFormPage({
    super.key,
    this.transactionId,
    this.initialType = TransactionType.expense,
  });

  final String? transactionId;
  final TransactionType initialType;

  @override
  ConsumerState<TransactionFormPage> createState() =>
      _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  final _amount = TextEditingController();
  final _description = TextEditingController();
  TransactionType _type = TransactionType.expense;
  String? _accountId;
  String? _categoryId;
  DateTime _date = DateTime.now();
  Transaction? _existing;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  void _initFrom(Transaction tx) {
    _existing = tx;
    _type = tx.type;
    _accountId = tx.accountId;
    _categoryId = tx.categoryId;
    _date = tx.transactionDate.toLocal();
    _amount.text = tx.amount.toString();
    _description.text = tx.description ?? '';
    _initialized = true;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final amount = int.tryParse(_amount.text.trim());
      if (amount == null) {
        throw ArgumentError('Amount must be a whole number.');
      }
      if (_accountId == null) {
        throw ArgumentError('Please select an account.');
      }
      if (_existing == null) {
        await ref.read(createTransactionProvider)(
          accountId: _accountId!,
          categoryId: _categoryId,
          type: _type,
          amount: amount,
          description: _description.text,
          transactionDate: _date,
        );
      } else {
        await ref.read(updateTransactionProvider)(
          _existing!,
          accountId: _accountId!,
          categoryId: _categoryId,
          type: _type,
          amount: amount,
          description: _description.text,
          transactionDate: _date,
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

  Future<void> _delete() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete transaction?',
      message: 'Account balances will be recalculated automatically.',
    );
    if (!ok) return;
    await ref.read(deleteTransactionProvider)(_existing!.id);
    invalidateFinanceData(ref);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).value ?? [];
    final categories = ref.watch(categoriesProvider).value ?? [];

    if (widget.transactionId != null && !_initialized) {
      final tx = ref
          .watch(transactionsProvider)
          .value
          ?.where((t) => t.id == widget.transactionId)
          .firstOrNull;
      if (tx != null) _initFrom(tx);
    }

    final selectableAccounts = accounts
        .where((a) => !a.isArchived || a.id == _accountId)
        .toList();
    final matchingCategories = categories
        .where((c) => c.type == _type)
        .toList();
    if (_categoryId != null &&
        !matchingCategories.any((c) => c.id == _categoryId)) {
      _categoryId = null;
    }

    return FScaffold(
      header: FHeader.nested(
        title: Text(_existing == null ? 'New Transaction' : 'Edit Transaction'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          if (_existing != null)
            FHeaderAction(
              icon: const Icon(Icons.delete_outline),
              semanticsLabel: 'Delete transaction',
              onPress: _delete,
            ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FSelect<TransactionType>(
            items: {for (final t in TransactionType.values) t.label: t},
            control: FSelectControl.managed(
              initial: _type,
              onChange: (value) {
                if (value != null) {
                  setState(() {
                    _type = value;
                    _categoryId = null;
                  });
                }
              },
            ),
            label: const Text('Type'),
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _amount),
            label: const Text('Amount (Rupiah)'),
            hint: '0',
            keyboardType: const TextInputType.numberWithOptions(signed: false),
          ),
          const SizedBox(height: 12),
          FSelect<String>(
            items: {
              for (final a in selectableAccounts)
                a.isArchived ? '${a.name} (archived)' : a.name: a.id,
            },
            control: FSelectControl.managed(
              initial: _accountId,
              onChange: (value) => _accountId = value,
            ),
            label: const Text('Account'),
            hint: 'Select account',
          ),
          const SizedBox(height: 12),
          FSelect<String>(
            items: {
              'No category': '',
              for (final c in matchingCategories) c.name: c.id,
            },
            control: FSelectControl.managed(
              initial: _categoryId ?? '',
              onChange: (value) =>
                  _categoryId = (value == null || value.isEmpty) ? null : value,
            ),
            label: const Text('Category (optional)'),
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _description),
            label: const Text('Description (optional)'),
            hint: 'e.g. Lunch with team',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Text('Date: ${formatDate(_date)}')),
              FButton(
                variant: .outline,
                size: .sm,
                onPress: _pickDate,
                child: const Text('Change date'),
              ),
            ],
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
