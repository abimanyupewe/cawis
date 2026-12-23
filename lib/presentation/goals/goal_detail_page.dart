import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/services/goal_summary.dart';
import '../../core/di/use_case_providers.dart';
import '../../core/utils/currency.dart';
import '../../domain/enums/goal_status.dart';
import '../state_providers.dart';
import '../widgets/common.dart';
import 'goals_page.dart';

class GoalDetailPage extends ConsumerWidget {
  const GoalDetailPage({super.key, required this.goalId});

  final String goalId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressList = ref.watch(goalProgressProvider);
    final pockets = ref.watch(pocketsProvider).value ?? const [];
    final item = progressList.value
        ?.where((p) => p.goal.id == goalId)
        .firstOrNull;

    if (item == null) {
      return FScaffold(
        header: FHeader.nested(
          title: const Text('Goal'),
          prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        ),
        child: const Center(child: FCircularProgress()),
      );
    }

    final GoalProgress progress = item;
    final goal = progress.goal;
    final pocket = goal.pocketId == null
        ? null
        : pockets.where((p) => p.id == goal.pocketId).firstOrNull;
    final archived = goal.status == GoalStatus.archived;

    return FScaffold(
      header: FHeader.nested(
        title: Text(goal.name),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          FHeaderAction(
            icon: const Icon(Icons.edit),
            semanticsLabel: 'Edit goal',
            onPress: () => context.push('/goals/$goalId/edit'),
          ),
          if (!archived)
            FHeaderAction(
              icon: const Icon(Icons.archive),
              semanticsLabel: 'Archive goal',
              onPress: () async {
                final ok = await showConfirmDialog(
                  context,
                  title: 'Archive goal?',
                  message:
                      '${goal.name} will be archived. Contributions history '
                      'is kept.',
                  confirmLabel: 'Archive',
                );
                if (!ok || !context.mounted) return;
                await ref.read(archiveGoalProvider)(goalId);
                invalidateFinanceData(ref);
                if (context.mounted) context.pop();
              },
            ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          FCard(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatRupiah(progress.contributed),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    'Target: ${formatRupiah(goal.targetAmount)} · '
                    '${goalStatusLabel(progress.effectiveStatus)}',
                  ),
                  if (goal.description != null) ...[
                    const SizedBox(height: 6),
                    Text(goal.description!),
                  ],
                  if (goal.deadline != null) ...[
                    const SizedBox(height: 4),
                    Text('Deadline: ${formatDate(goal.deadline!.toLocal())}'),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    pocket == null
                        ? 'Pocket: not linked'
                        : 'Pocket: ${pocket.name}',
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress.progress,
                      minHeight: 8,
                      color: goalStatusColor(progress.effectiveStatus),
                      backgroundColor: const Color(0xFFE5E7EB),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${progress.percent}%'
                    '${progress.achieved ? ' · Goal reached' : ' · Remaining: ${formatRupiah(progress.remaining)}'}',
                  ),
                  const SizedBox(height: 12),
                  FButton(
                    onPress: archived
                        ? null
                        : () => context.push('/goals/$goalId/contribute'),
                    child: const Text('Add Contribution'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
