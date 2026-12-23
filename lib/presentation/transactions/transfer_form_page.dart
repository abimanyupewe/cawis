import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../domain/entities/transfer_group.dart';
import '../state_providers.dart';
import '../widgets/common.dart';
import '../widgets/error_text.dart';

class TransferFormPage extends ConsumerStatefulWidget {
  const TransferFormPage({super.key, this.transferId});

  final String? transferId;

  @override
  ConsumerState<TransferFormPage> createState() => _TransferFormPageState();
}

class _TransferFormPageState extends ConsumerState<TransferFormPage> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  String? _sourceId;
  String? _destinationId;
  DateTime _date = DateTime.now();
  TransferGroup? _existing;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _initFrom(TransferGroup tr) {
    _existing = tr;
    _sourceId = tr.sourceAccountId;
    _destinationId = tr.destinationAccountId;
    _date = tr.transferDate.toLocal();
    _amount.text = tr.amount.toString();
    _note.text = tr.note ?? '';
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
      if (_sourceId == null || _destinationId == null) {
        throw ArgumentError('Please select source and destination accounts.');
      }
      if (_existing == null) {
        await ref.read(createTransferProvider)(
          sourceAccountId: _sourceId!,
          destinationAccountId: _destinationId!,
          amount: amount,
          transferDate: _date,
          note: _note.text,
        );
      } else {
        await ref.read(updateTransferProvider)(
          _existing!,
          sourceAccountId: _sourceId!,
          destinationAccountId: _destinationId!,
          amount: amount,
          transferDate: _date,
          note: _note.text,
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
      title: 'Delete transfer?',
      message: 'Both account balances will be recalculated.',
    );
    if (!ok) return;
    await ref.read(deleteTransferProvider)(_existing!.id);
    invalidateFinanceData(ref);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).value ?? [];

    if (widget.transferId != null && !_initialized) {
      final tr = ref
          .watch(transfersProvider)
          .value
          ?.where((t) => t.id == widget.transferId)
          .firstOrNull;
      if (tr != null) _initFrom(tr);
    }

    final selectable = accounts
        .where(
          (a) => !a.isArchived || a.id == _sourceId || a.id == _destinationId,
        )
        .toList();

    return FScaffold(
      header: FHeader.nested(
        title: Text(_existing == null ? 'New Transfer' : 'Edit Transfer'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          if (_existing != null)
            FHeaderAction(
              icon: const Icon(Icons.delete_outline),
              semanticsLabel: 'Delete transfer',
              onPress: _delete,
            ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FSelect<String>(
            items: {for (final a in selectable) a.name: a.id},
            control: FSelectControl.managed(
              initial: _sourceId,
              onChange: (v) => _sourceId = v,
            ),
            label: const Text('Source account'),
            hint: 'Select source',
          ),
          const SizedBox(height: 12),
          FSelect<String>(
            items: {for (final a in selectable) a.name: a.id},
            control: FSelectControl.managed(
              initial: _destinationId,
              onChange: (v) => _destinationId = v,
            ),
            label: const Text('Destination account'),
            hint: 'Select destination',
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _amount),
            label: const Text('Amount (Rupiah)'),
            hint: '0',
            keyboardType: const TextInputType.numberWithOptions(signed: false),
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _note),
            label: const Text('Note (optional)'),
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
