import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../core/utils/currency.dart';
import '../state_providers.dart';
import '../widgets/error_text.dart';

class GoalContributionPage extends ConsumerStatefulWidget {
  const GoalContributionPage({super.key, required this.goalId});

  final String goalId;

  @override
  ConsumerState<GoalContributionPage> createState() =>
      _GoalContributionPageState();
}

class _GoalContributionPageState extends ConsumerState<GoalContributionPage> {
  final _amount = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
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
      await ref.read(addGoalContributionProvider)(
        goalId: widget.goalId,
        amount: amount,
      );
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
    final progress = ref
        .watch(goalProgressProvider)
        .value
        ?.where((p) => p.goal.id == widget.goalId)
        .firstOrNull;

    return FScaffold(
      header: FHeader.nested(
        title: const Text('Add Contribution'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (progress != null) ...[
            Text(
              progress.goal.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text(
              '${formatRupiah(progress.contributed)} / '
              '${formatRupiah(progress.goal.targetAmount)}',
            ),
            const SizedBox(height: 12),
          ],
          FTextField(
            control: FTextFieldControl.managed(controller: _amount),
            label: const Text('Contribution amount (Rupiah)'),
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
