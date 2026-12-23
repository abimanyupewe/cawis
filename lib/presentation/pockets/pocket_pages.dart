import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../core/utils/currency.dart';
import '../../domain/enums/pocket_status.dart';
import '../../domain/enums/pocket_transaction_type.dart';
import '../state_providers.dart';
import '../widgets/common.dart';

String pocketEntryLabel(PocketTransactionType type) => switch (type) {
  PocketTransactionType.allocate => 'Allocate',
  PocketTransactionType.withdraw => 'Withdraw',
  PocketTransactionType.moveIn => 'Move in',
  PocketTransactionType.moveOut => 'Move out',
};

class PocketsPage extends ConsumerWidget {
  const PocketsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pockets = ref.watch(pocketsProvider);
    final balances = ref.watch(pocketBalancesProvider);

    return FScaffold(
      header: FHeader.nested(
        title: const Text(
          'Pockets',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          FHeaderAction(
            icon: const Icon(Icons.add),
            semanticsLabel: 'Add pocket',
            onPress: () => context.push('/pockets/new'),
          ),
        ],
      ),
      child: pockets.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('No pockets yet. Create one to allocate money.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final pocket = items[index];
              final archived = pocket.status == PocketStatus.archived;
              return FCard(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.push('/pockets/${pocket.id}'),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pocket.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              if (pocket.description != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  pocket.description!,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                              if (archived)
                                const Text(
                                  'Archived',
                                  style: TextStyle(fontSize: 12),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          formatRupiah(balances.value?[pocket.id] ?? 0),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class PocketDetailPage extends ConsumerWidget {
  const PocketDetailPage({super.key, required this.pocketId});

  final String pocketId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pockets = ref.watch(pocketsProvider);
    final balances = ref.watch(pocketBalancesProvider);
    final history = ref.watch(pocketHistoryProvider(pocketId));
    final pocket = pockets.value?.where((p) => p.id == pocketId).firstOrNull;

    if (pocket == null) {
      return FScaffold(
        header: FHeader.nested(
          title: const Text('Pocket'),
          prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        ),
        child: const Center(child: FCircularProgress()),
      );
    }

    final archived = pocket.status == PocketStatus.archived;
    return FScaffold(
      header: FHeader.nested(
        title: Text(pocket.name),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          FHeaderAction(
            icon: const Icon(Icons.edit),
            semanticsLabel: 'Edit pocket',
            onPress: () => context.push('/pockets/$pocketId/edit'),
          ),
          if (!archived)
            FHeaderAction(
              icon: const Icon(Icons.archive),
              semanticsLabel: 'Archive pocket',
              onPress: () async {
                final ok = await showConfirmDialog(
                  context,
                  title: 'Archive pocket?',
                  message:
                      '${pocket.name} will no longer accept allocations. '
                      'History is kept.',
                  confirmLabel: 'Archive',
                );
                if (!ok || !context.mounted) return;
                await ref.read(archivePocketProvider)(pocketId);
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
                    formatRupiah(balances.value?[pocketId] ?? 0),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (pocket.description != null) ...[
                    const SizedBox(height: 4),
                    Text(pocket.description!),
                  ],
                  if (archived) const Text('Status: Archived'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FButton(
                        size: .sm,
                        onPress: archived
                            ? null
                            : () => context.push('/pockets/$pocketId/allocate'),
                        child: const Text('Allocate'),
                      ),
                      FButton(
                        variant: .outline,
                        size: .sm,
                        onPress: archived
                            ? null
                            : () => context.push('/pockets/$pocketId/withdraw'),
                        child: const Text('Withdraw'),
                      ),
                      FButton(
                        variant: .outline,
                        size: .sm,
                        onPress: archived
                            ? null
                            : () => context.push('/pockets/$pocketId/move'),
                        child: const Text('Move'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Allocation history',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          history.when(
            loading: () => const Center(child: FCircularProgress()),
            error: (e, _) => Text('Error: $e'),
            data: (entries) {
              if (entries.isEmpty) {
                return const Text('No pocket activity yet.');
              }
              return Column(
                children: [
                  for (final entry in entries.reversed)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FCard(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      pocketEntryLabel(entry.type),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      formatDate(entry.createdAt),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${entry.type == PocketTransactionType.allocate || entry.type == PocketTransactionType.moveIn ? '+' : '-'}${formatRupiah(entry.amount)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
