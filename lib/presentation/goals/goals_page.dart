import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/services/goal_summary.dart';
import '../../core/utils/currency.dart';
import '../../domain/enums/goal_status.dart';
import '../state_providers.dart';
import '../widgets/common.dart';

String goalStatusLabel(GoalStatus status) => switch (status) {
  GoalStatus.active => 'Active',
  GoalStatus.completed => 'Completed',
  GoalStatus.archived => 'Archived',
};

Color goalStatusColor(GoalStatus status) => switch (status) {
  GoalStatus.active => const Color(0xFF2563EB),
  GoalStatus.completed => const Color(0xFF16A34A),
  GoalStatus.archived => const Color(0xFF6B7280),
};

class GoalProgressCard extends StatelessWidget {
  const GoalProgressCard({super.key, required this.progress, this.onTap});

  final GoalProgress progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final goal = progress.goal;
    final color = goalStatusColor(progress.effectiveStatus);
    return FCard(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      goal.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    goalStatusLabel(progress.effectiveStatus),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              if (goal.deadline != null) ...[
                const SizedBox(height: 2),
                Text(
                  'Deadline: ${formatDate(goal.deadline!.toLocal())}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress.progress,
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
                      '${formatRupiah(progress.contributed)} / '
                      '${formatRupiah(goal.targetAmount)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  Text(
                    '${progress.percent}%',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              if (!progress.achieved) ...[
                const SizedBox(height: 2),
                Text(
                  'Remaining: ${formatRupiah(progress.remaining)}',
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class GoalsPage extends ConsumerWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(goalProgressProvider);

    return FScaffold(
      header: FHeader.nested(
        title: const Text(
          'Financial Goals',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          FHeaderAction(
            icon: const Icon(Icons.add),
            semanticsLabel: 'Add goal',
            onPress: () => context.push('/goals/new'),
          ),
        ],
      ),
      child: progress.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('No goals yet. Create one to start saving.'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => invalidateFinanceData(ref),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = items[index];
                return GoalProgressCard(
                  progress: item,
                  onTap: () => context.push('/goals/${item.goal.id}'),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
