import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/services/dashboard_summary.dart';
import '../../core/di/providers.dart';
import '../../core/utils/currency.dart';
import '../../domain/enums/transaction_type.dart';
import '../budgets/budgets_page.dart';
import '../goals/goals_page.dart';
import '../state_providers.dart';
import '../widgets/common.dart';
import '../widgets/labels.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  static const _incomeColor = Color(0xFF16A34A);
  static const _expenseColor = Color(0xFFDC2626);

  Future<void> _toggleHideBalance() async {
    final hidden = ref.read(hideBalanceProvider).value ?? false;
    await ref
        .read(appSettingsRepositoryProvider)
        .set('hide_balance', (!hidden).toString());
    ref.invalidate(hideBalanceProvider);
  }

  void _shiftMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  String _monthLabel(DateTime d) {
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

  String _monthlyLabel(int value, bool hidden) =>
      hidden ? '••••••' : formatRupiah(value);

  @override
  Widget build(BuildContext context) {
    final hidden = ref.watch(hideBalanceProvider).value ?? false;
    final summary = ref.watch(dashboardSummaryProvider);
    final transactions = ref.watch(transactionsProvider).value ?? const [];
    final budgetProgress = ref.watch(budgetProgressProvider).value ?? const [];
    final goalProgress = ref.watch(goalProgressProvider).value ?? const [];
    final accounts = ref.watch(accountsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final accountMap = {for (final a in accounts) a.id: a.name};
    final categoryMap = {for (final c in categories) c.id: c.name};

    final from = DateTime(_month.year, _month.month, 1);
    final to = DateTime(_month.year, _month.month + 1, 0);
    final totals = DashboardCalculator.incomeExpense(
      transactions: transactions,
      from: from,
      to: to,
    );
    final maxTotal = [
      totals.income,
      totals.expense,
    ].fold(1, (a, b) => a > b ? a : b);
    final incomeHeight = 20 + 80 * totals.income / maxTotal;
    final expenseHeight = 20 + 80 * totals.expense / maxTotal;

    return FScaffold(
      header: FHeader(
        title: const Text(
          'Dashboard',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        suffixes: [
          FHeaderAction(
            icon: const Icon(Icons.bar_chart),
            semanticsLabel: 'Reports and analytics',
            onPress: () => context.push('/reports'),
          ),
          FHeaderAction(
            icon: Icon(hidden ? Icons.visibility_off : Icons.visibility),
            semanticsLabel: hidden ? 'Show balance' : 'Hide balance',
            onPress: _toggleHideBalance,
          ),
        ],
      ),
      child: RefreshIndicator(
        onRefresh: () async => invalidateFinanceData(ref),
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Text('Hello · ${formatDate(DateTime.now())}'),
            const SizedBox(height: 12),
            summary.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: FCircularProgress(),
                ),
              ),
              error: (e, _) => Text('Error: $e'),
              data: (data) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SectionCard(
                    title: 'Total Balance',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hidden ? '••••••' : formatRupiah(data.totalBalance),
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Sum of active accounts · Pockets excluded',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Income & Expense',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            FButton(
                              variant: .outline,
                              size: .sm,
                              onPress: () => _shiftMonth(-1),
                              child: const Icon(Icons.chevron_left, size: 18),
                            ),
                            Expanded(
                              child: Center(
                                child: Text(
                                  _monthLabel(_month),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            FButton(
                              variant: .outline,
                              size: .sm,
                              onPress: () => _shiftMonth(1),
                              child: const Icon(Icons.chevron_right, size: 18),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    'Income',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _monthlyLabel(totals.income, hidden),
                                    style: const TextStyle(
                                      color: _incomeColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    'Expense',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _monthlyLabel(totals.expense, hidden),
                                    style: const TextStyle(
                                      color: _expenseColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 110,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _Bar(
                                label: 'In',
                                height: incomeHeight,
                                color: _incomeColor,
                              ),
                              const SizedBox(width: 24),
                              _Bar(
                                label: 'Out',
                                height: expenseHeight,
                                color: _expenseColor,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Financial Overview',
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Net this month: '
                            '${_monthlyLabel(totals.income - totals.expense, hidden)}',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'My Pockets',
                    trailing: FButton(
                      variant: .outline,
                      size: .sm,
                      onPress: () => context.go('/pockets'),
                      child: const Text('See all'),
                    ),
                    child: data.pockets.isEmpty
                        ? const Text('No pockets yet.')
                        : Column(
                            children: [
                              for (final p
                                  in data.pockets
                                      .where(
                                        (p) =>
                                            p.pocket.status.dbValue == 'ACTIVE',
                                      )
                                      .take(3))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      Expanded(child: Text(p.pocket.name)),
                                      Text(
                                        hidden
                                            ? '••••••'
                                            : formatRupiah(p.balance),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Budgets',
                    trailing: FButton(
                      variant: .outline,
                      size: .sm,
                      onPress: () => context.push('/budgets'),
                      child: const Text('See all'),
                    ),
                    child: budgetProgress.isEmpty
                        ? const Text('No budgets yet.')
                        : Column(
                            children: [
                              for (final p in budgetProgress.take(3))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              p.budget.name ??
                                                  categoryMap[p
                                                      .budget
                                                      .categoryId] ??
                                                  'Budget',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            hidden
                                                ? '••••••'
                                                : '${p.usagePercent}%',
                                            style: TextStyle(
                                              color: budgetHealthColor(
                                                p.health,
                                              ),
                                              fontWeight: FontWeight.w600,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: LinearProgressIndicator(
                                          value: p.usage.clamp(0, 1),
                                          minHeight: 6,
                                          color: budgetHealthColor(p.health),
                                          backgroundColor: const Color(
                                            0xFFE5E7EB,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        hidden
                                            ? '•••••• / ${formatRupiah(p.budget.amount)}'
                                            : '${formatRupiah(p.spent)} / ${formatRupiah(p.budget.amount)}',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Financial Goals',
                    trailing: FButton(
                      variant: .outline,
                      size: .sm,
                      onPress: () => context.go('/goals'),
                      child: const Text('See all'),
                    ),
                    child: goalProgress.isEmpty
                        ? const Text('No goals yet.')
                        : Column(
                            children: [
                              for (final p in goalProgress.take(3))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () =>
                                        context.push('/goals/${p.goal.id}'),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                p.goal.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                            Text(
                                              '${p.percent}%',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          child: LinearProgressIndicator(
                                            value: p.progress,
                                            minHeight: 6,
                                            color: goalStatusColor(
                                              p.effectiveStatus,
                                            ),
                                            backgroundColor: const Color(
                                              0xFFE5E7EB,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          hidden
                                              ? '•••••• / ${formatRupiah(p.goal.targetAmount)}'
                                              : '${formatRupiah(p.contributed)} / ${formatRupiah(p.goal.targetAmount)}',
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                  ),
                  const SizedBox(height: 12),
                  _SectionCard(
                    title: 'Recent Transactions',
                    child: data.recentEntries.isEmpty
                        ? const Text('No transactions yet.')
                        : Column(
                            children: [
                              for (final entry in data.recentEntries)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _RecentEntry(
                                    entry: entry,
                                    hidden: hidden,
                                    accountMap: accountMap,
                                    categoryMap: categoryMap,
                                  ),
                                ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return FCard(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.label, required this.height, required this.color});

  final String label;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          width: 28,
          height: height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class _RecentEntry extends StatelessWidget {
  const _RecentEntry({
    required this.entry,
    required this.hidden,
    required this.accountMap,
    required this.categoryMap,
  });

  final DashboardEntry entry;
  final bool hidden;
  final Map<String, String> accountMap;
  final Map<String, String> categoryMap;

  @override
  Widget build(BuildContext context) {
    final tx = entry.transaction;
    final tr = entry.transfer;
    final String title;
    final String subtitle;
    final int amount;
    final Color color;
    final VoidCallback onTap;

    if (tx != null) {
      final isIncome = tx.type == TransactionType.income;
      final categoryName = tx.categoryId == null
          ? null
          : categoryMap[tx.categoryId];
      title = tx.description ?? categoryName ?? tx.type.label;
      subtitle = [
        formatDate(tx.transactionDate),
        tx.type.label,
        ?categoryName,
        accountMap[tx.accountId] ?? '-',
      ].join(' · ');
      amount = isIncome ? tx.amount : -tx.amount;
      color = isIncome ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
      onTap = () => context.push('/transactions/${tx.id}/edit');
    } else {
      final source = accountMap[tr!.sourceAccountId] ?? '-';
      final dest = accountMap[tr.destinationAccountId] ?? '-';
      title = tr.note?.isNotEmpty ?? false
          ? tr.note!
          : 'Transfer $source → $dest';
      subtitle = '${formatDate(tr.transferDate)} · Transfer $source → $dest';
      amount = tr.amount;
      color = const Color(0xFF2563EB);
      onTap = () => context.push('/transfer/${tr.id}/edit');
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
          Text(
            hidden ? '••••••' : formatSignedAmount(amount),
            style: TextStyle(fontWeight: FontWeight.w600, color: color),
          ),
        ],
      ),
    );
  }
}
