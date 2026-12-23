import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../core/utils/currency.dart';
import '../../domain/enums/pocket_status.dart';
import '../state_providers.dart';
import '../widgets/error_text.dart';

enum PocketActionMode { allocate, withdraw, move }

class PocketActionPage extends ConsumerStatefulWidget {
  const PocketActionPage({
    super.key,
    required this.pocketId,
    required this.mode,
  });

  final String pocketId;
  final PocketActionMode mode;

  @override
  ConsumerState<PocketActionPage> createState() => _PocketActionPageState();
}

class _PocketActionPageState extends ConsumerState<PocketActionPage> {
  final _amount = TextEditingController();
  String? _destinationId;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  String get _title => switch (widget.mode) {
    PocketActionMode.allocate => 'Allocate Funds',
    PocketActionMode.withdraw => 'Withdraw Funds',
    PocketActionMode.move => 'Move Funds',
  };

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
      switch (widget.mode) {
        case PocketActionMode.allocate:
          await ref.read(allocateToPocketProvider)(
            pocketId: widget.pocketId,
            amount: amount,
          );
        case PocketActionMode.withdraw:
          await ref.read(withdrawFromPocketProvider)(
            pocketId: widget.pocketId,
            amount: amount,
          );
        case PocketActionMode.move:
          if (_destinationId == null) {
            throw ArgumentError('Please select a destination pocket.');
          }
          await ref.read(moveBetweenPocketsProvider)(
            sourcePocketId: widget.pocketId,
            destinationPocketId: _destinationId!,
            amount: amount,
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
    final pockets = ref.watch(pocketsProvider).value ?? const [];
    final balances = ref.watch(pocketBalancesProvider).value ?? const {};
    final current = pockets.where((p) => p.id == widget.pocketId).firstOrNull;
    final destinations = pockets
        .where(
          (p) => p.id != widget.pocketId && p.status == PocketStatus.active,
        )
        .toList();

    return FScaffold(
      header: FHeader.nested(
        title: Text(_title),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (current != null)
            Text(
              '${current.name} · ${formatRupiah(balances[widget.pocketId] ?? 0)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          const SizedBox(height: 12),
          if (widget.mode == PocketActionMode.move) ...[
            FSelect<String>(
              items: {for (final p in destinations) p.name: p.id},
              control: FSelectControl.managed(
                initial: _destinationId,
                onChange: (v) => _destinationId = v,
              ),
              label: const Text('Destination pocket'),
              hint: 'Select destination',
            ),
            const SizedBox(height: 12),
          ],
          FTextField(
            control: FTextFieldControl.managed(controller: _amount),
            label: const Text('Amount (Rupiah)'),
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
