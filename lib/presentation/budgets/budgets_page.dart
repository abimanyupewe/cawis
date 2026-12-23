import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/services/budget_summary.dart';
import '../../core/utils/currency.dart';
import '../state_providers.dart';
import '../widgets/common.dart';

Color budgetHealthColor(BudgetHealth health) => switch (health) {
  BudgetHealth.safe => const Color(0xFF16A34A),
  BudgetHealth.warning => const Color(0xFFD97706),
  BudgetHealth.exceeded => const Color(0xFFDC2626),
};

String budgetHealthLabel(BudgetHealth health) => switch (health) {
  BudgetHealth.safe => 'On track',
  BudgetHealth.warning => 'Near limit',
  BudgetHealth.exceeded => 'Over budget',
};

class BudgetsPage extends ConsumerWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(budgetProgressProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final categoryMap = {for (final c in categories) c.id: c};

    return FScaffold(
      header: FHeader.nested(
        title: const Text(
          'Budgets',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          FHeaderAction(
            icon: const Icon(Icons.add),
            semanticsLabel: 'Add budget',
            onPress: () => context.push('/budgets/new'),
          ),
        ],
      ),
      child: progress.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('No budgets yet. Create one to track spending.'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => invalidateFinanceData(ref),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final p = items[index];
                final category = categoryMap[p.budget.categoryId];
                final color = budgetHealthColor(p.health);
                return FCard(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.push('/budgets/${p.budget.id}/edit'),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  p.budget.name ?? category?.name ?? 'Budget',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              Text(
                                budgetHealthLabel(p.health),
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${category?.name ?? '-'} · '
                            '${formatDate(p.budget.startDate)} – '
                            '${formatDate(p.budget.endDate)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: p.usage.clamp(0, 1),
                              minHeight: 8,
                              color: color,
                              backgroundColor: const Color(0xFFE5E7EB),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${formatRupiah(p.spent)} / '
                                  '${formatRupiah(p.budget.amount)}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                              Text(
                                '${p.usagePercent}%',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p.remaining >= 0
                                ? 'Remaining: ${formatRupiah(p.remaining)}'
                                : 'Over by: ${formatRupiah(-p.remaining)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
