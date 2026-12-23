import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../domain/entities/budget.dart';
import '../../domain/enums/category_type.dart';
import '../state_providers.dart';
import '../widgets/common.dart';
import '../widgets/error_text.dart';

class BudgetFormPage extends ConsumerStatefulWidget {
  const BudgetFormPage({super.key, this.budgetId});

  final String? budgetId;

  @override
  ConsumerState<BudgetFormPage> createState() => _BudgetFormPageState();
}

class _BudgetFormPageState extends ConsumerState<BudgetFormPage> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  String? _categoryId;
  late DateTime _startDate;
  late DateTime _endDate;
  Budget? _existing;
  bool _initialized = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month + 1, 0);
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _initFrom(Budget budget) {
    _existing = budget;
    _name.text = budget.name ?? '';
    _amount.text = budget.amount.toString();
    _categoryId = budget.categoryId;
    _startDate = budget.startDate.toLocal();
    _endDate = budget.endDate.toLocal();
    _initialized = true;
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate.isBefore(picked)) _endDate = picked;
      } else {
        _endDate = picked;
      }
    });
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
      if (_categoryId == null) {
        throw ArgumentError('Please select an expense category.');
      }
      if (_existing == null) {
        await ref.read(createBudgetProvider)(
          categoryId: _categoryId!,
          name: _name.text,
          amount: amount,
          startDate: _startDate,
          endDate: _endDate,
        );
      } else {
        await ref.read(updateBudgetProvider)(
          _existing!,
          categoryId: _categoryId!,
          name: _name.text,
          amount: amount,
          startDate: _startDate,
          endDate: _endDate,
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
      title: 'Delete budget?',
      message: 'Transactions are not deleted; only the budget is removed.',
    );
    if (!ok) return;
    await ref.read(deleteBudgetProvider)(_existing!.id);
    invalidateFinanceData(ref);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final expenseCategories = categories
        .where((c) => c.type == CategoryType.expense)
        .toList();

    if (widget.budgetId != null && !_initialized) {
      final budget = ref
          .watch(budgetsProvider)
          .value
          ?.where((b) => b.id == widget.budgetId)
          .firstOrNull;
      if (budget != null) _initFrom(budget);
    }

    return FScaffold(
      header: FHeader.nested(
        title: Text(_existing == null ? 'New Budget' : 'Edit Budget'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          if (_existing != null)
            FHeaderAction(
              icon: const Icon(Icons.delete_outline),
              semanticsLabel: 'Delete budget',
              onPress: _delete,
            ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FTextField(
            control: FTextFieldControl.managed(controller: _name),
            label: const Text('Budget name (optional)'),
            hint: 'e.g. Monthly food budget',
          ),
          const SizedBox(height: 12),
          FSelect<String>(
            items: {for (final c in expenseCategories) c.name: c.id},
            control: FSelectControl.managed(
              initial: _categoryId,
              onChange: (v) => _categoryId = v,
            ),
            label: const Text('Expense category'),
            hint: 'Select category',
          ),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _amount),
            label: const Text('Budget amount (Rupiah)'),
            hint: '0',
            keyboardType: const TextInputType.numberWithOptions(signed: false),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FButton(
                  variant: .outline,
                  size: .sm,
                  onPress: () => _pickDate(isStart: true),
                  child: Text('Start: ${formatDate(_startDate)}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FButton(
                  variant: .outline,
                  size: .sm,
                  onPress: () => _pickDate(isStart: false),
                  child: Text('End: ${formatDate(_endDate)}'),
                ),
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
