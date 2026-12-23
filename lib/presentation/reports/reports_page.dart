import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/services/report_calculator.dart';
import '../../core/utils/currency.dart';
import '../state_providers.dart';
import '../widgets/common.dart';

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  static String monthLabel(DateTime d) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${names[d.month - 1]} ${d.year}';
  }

  String _money(int value, bool hidden, {bool signed = false}) {
    if (hidden) return '••••••';
    return signed ? formatSignedAmount(value) : formatRupiah(value);
  }

  String _delta(int current, int previous, bool hidden) {
    final diff = current - previous;
    if (hidden) return '••••••';
    return '${diff > 0 ? '+' : ''}${formatRupiah(diff)} vs previous';
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final hidden = ref.watch(hideBalanceProvider).value ?? false;
    final categoryMap = {for (final c in categories) c.id: c.name};

    final range = ReportCalculator.monthRange(_month);
    final prevMonth = DateTime(_month.year, _month.month - 1, 1);
    final prevRange = ReportCalculator.monthRange(prevMonth);
    final current = ReportCalculator.summary(
      transactions: transactions,
      from: range.from,
      to: range.to,
    );
    final previous = ReportCalculator.summary(
      transactions: transactions,
      from: prevRange.from,
      to: prevRange.to,
    );
    final byCategory = ReportCalculator.expenseByCategory(
      transactions: transactions,
      from: range.from,
      to: range.to,
    );

    final history = <(DateTime, ReportSummary)>[
      for (var i = 5; i >= 0; i--)
        () {
          final m = DateTime(_month.year, _month.month - i, 1);
          final r = ReportCalculator.monthRange(m);
          return (
            m,
            ReportCalculator.summary(
              transactions: transactions,
              from: r.from,
              to: r.to,
            ),
          );
        }(),
    ];

    return FScaffold(
      header: FHeader.nested(
        title: const Text(
          'Reports & Analytics',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Row(
            children: [
              FButton(
                variant: .outline,
                size: .sm,
                onPress: () => setState(
                  () => _month = DateTime(_month.year, _month.month - 1),
                ),
                child: const Icon(Icons.chevron_left, size: 18),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    monthLabel(_month),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              FButton(
                variant: .outline,
                size: .sm,
                onPress: () => setState(
                  () => _month = DateTime(_month.year, _month.month + 1),
                ),
                child: const Icon(Icons.chevron_right, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          FCard(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Cashflow',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  _MetricRow(
                    label: 'Income',
                    value: _money(current.income, hidden),
                    color: const Color(0xFF269B65),
                  ),
                  _MetricRow(
                    label: 'Expense',
                    value: _money(current.expense, hidden),
                    color: const Color(0xFFDC5555),
                  ),
                  const Divider(),
                  _MetricRow(
                    label: 'Net cashflow',
                    value: _money(current.cashflow, hidden, signed: true),
                    color: current.cashflow >= 0
                        ? const Color(0xFF269B65)
                        : const Color(0xFFDC5555),
                    bold: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FCard(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Period comparison',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Compared with ${monthLabel(prevMonth)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Income: ${_delta(current.income, previous.income, hidden)}',
                  ),
                  Text(
                    'Expense: ${_delta(current.expense, previous.expense, hidden)}',
                  ),
                  Text(
                    'Cashflow: ${_delta(current.cashflow, previous.cashflow, hidden)}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FCard(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Expense by category',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  if (byCategory.isEmpty)
                    const Text('No expenses in this period.')
                  else
                    for (final item in byCategory)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.categoryId == null
                                        ? 'Uncategorized'
                                        : categoryMap[item.categoryId] ??
                                              'Unknown category',
                                  ),
                                ),
                                Text(
                                  _money(item.amount, hidden),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: current.expense == 0
                                    ? 0
                                    : item.amount / current.expense,
                                minHeight: 6,
                                color: const Color(0xFFFF6548),
                                backgroundColor: const Color(0xFFEAE4EB),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              current.expense == 0
                                  ? '0%'
                                  : '${(item.amount * 100 / current.expense).round()}%',
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FCard(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Historical summary',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  for (final (month, summary) in history)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            monthLabel(month),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'In ${_money(summary.income, hidden)} · '
                            'Out ${_money(summary.expense, hidden)} · '
                            'Net ${_money(summary.cashflow, hidden, signed: true)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Internal transfers are not counted as income or expense.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.value,
    required this.color,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
