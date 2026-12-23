import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../domain/entities/financial_goal.dart';
import '../../domain/enums/pocket_status.dart';
import '../state_providers.dart';
import '../widgets/common.dart';
import '../widgets/error_text.dart';

class GoalFormPage extends ConsumerStatefulWidget {
  const GoalFormPage({super.key, this.goalId});

  final String? goalId;

  @override
  ConsumerState<GoalFormPage> createState() => _GoalFormPageState();
}

class _GoalFormPageState extends ConsumerState<GoalFormPage> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _target = TextEditingController();
  DateTime? _deadline;
  String? _pocketId;
  FinancialGoal? _existing;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _target.dispose();
    super.dispose();
  }

  void _initFrom(FinancialGoal goal) {
    _existing = goal;
    _name.text = goal.name;
    _description.text = goal.description ?? '';
    _target.text = goal.targetAmount.toString();
    _deadline = goal.deadline?.toLocal();
    _pocketId = goal.pocketId;
    _initialized = true;
  }

  Future<void> _pickDeadline() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final target = int.tryParse(_target.text.trim());
      if (target == null) {
        throw ArgumentError('Target amount must be a whole number.');
      }
      if (_existing == null) {
        await ref.read(createGoalProvider)(
          name: _name.text,
          targetAmount: target,
          deadline: _deadline,
          description: _description.text,
          pocketId: _pocketId,
        );
      } else {
        await ref.read(updateGoalProvider)(
          _existing!,
          name: _name.text,
          targetAmount: target,
          deadline: _deadline,
          description: _description.text,
          pocketId: _pocketId,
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
      title: 'Delete goal?',
      message: 'Contributions recorded for this goal will also be removed.',
    );
    if (!ok) return;
    await ref.read(deleteGoalProvider)(_existing!.id);
    invalidateFinanceData(ref);
    if (mounted) context.go('/goals');
  }

  @override
  Widget build(BuildContext context) {
    final pockets = ref.watch(pocketsProvider).value ?? const [];

    if (widget.goalId != null && !_initialized) {
      final goal = ref
          .watch(goalsProvider)
          .value
          ?.where((g) => g.id == widget.goalId)
          .firstOrNull;
      if (goal != null) _initFrom(goal);
    }

    final activePockets = pockets
        .where((p) => p.status == PocketStatus.active || p.id == _pocketId)
        .toList();

    return FScaffold(
      header: FHeader.nested(
        title: Text(_existing == null ? 'New Goal' : 'Edit Goal'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          if (_existing != null)
            FHeaderAction(
              icon: const Icon(Icons.delete_outline),
              semanticsLabel: 'Delete goal',
              onPress: _delete,
            ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FTextField(
            control: FTextFieldControl.managed(controller: _name),
            label: const Text('Goal name'),
            hint: 'e.g. Emergency Fund',
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _description),
            label: const Text('Description (optional)'),
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _target),
            label: const Text('Target amount (Rupiah)'),
            hint: '0',
            keyboardType: const TextInputType.numberWithOptions(signed: false),
          ),
          const SizedBox(height: 12),
          FSelect<String>(
            items: {
              'No pocket': '',
              for (final p in activePockets) p.name: p.id,
            },
            control: FSelectControl.managed(
              initial: _pocketId ?? '',
              onChange: (v) => _pocketId = (v == null || v.isEmpty) ? null : v,
            ),
            label: const Text('Linked pocket (optional)'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  _deadline == null
                      ? 'Deadline: none'
                      : 'Deadline: ${formatDate(_deadline!)}',
                ),
              ),
              if (_deadline != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FButton(
                    variant: .outline,
                    size: .sm,
                    onPress: () => setState(() => _deadline = null),
                    child: const Text('Clear'),
                  ),
                ),
              FButton(
                variant: .outline,
                size: .sm,
                onPress: _pickDeadline,
                child: const Text('Set date'),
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
