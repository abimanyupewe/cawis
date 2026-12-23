import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../core/utils/currency.dart';
import '../../domain/enums/transaction_type.dart';
import '../state_providers.dart';
import '../widgets/common.dart';
import '../widgets/labels.dart';

class AccountListPage extends ConsumerWidget {
  const AccountListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final balances = ref.watch(accountBalancesProvider);

    return FScaffold(
      header: FHeader(
        title: const Text(
          'Accounts',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        suffixes: [
          FHeaderAction(
            icon: const Icon(Icons.add),
            semanticsLabel: 'Add account',
            onPress: () => context.push('/accounts/new'),
          ),
        ],
      ),
      child: accounts.when(
        loading: () => const Center(child: FCircularProgress()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('No accounts yet. Add your first account.'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => invalidateFinanceData(ref),
            child: ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final account = items[index];
                final balance = balances.value?[account.id] ?? 0;
                return FCard(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.push('/accounts/${account.id}'),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  account.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  [
                                    account.accountType.label,
                                    if (account.provider != null)
                                      account.provider!,
                                    if (account.isArchived) 'Archived',
                                  ].join(' · '),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            formatRupiah(balance),
                            style: const TextStyle(fontWeight: FontWeight.w600),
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

class AccountDetailPage extends ConsumerWidget {
  const AccountDetailPage({super.key, required this.accountId});

  final String accountId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final balances = ref.watch(accountBalancesProvider);
    final transactions = ref.watch(transactionsProvider);
    final transfers = ref.watch(transfersProvider);

    final account = accounts.value?.where((a) => a.id == accountId).firstOrNull;
    if (account == null) {
      return FScaffold(
        header: FHeader.nested(
          title: const Text('Account'),
          prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        ),
        child: const Center(child: FCircularProgress()),
      );
    }

    final balance = balances.value?[accountId] ?? 0;
    final accountTxs = (transactions.value ?? [])
        .where((t) => t.accountId == accountId)
        .toList();
    final accountTransfers = (transfers.value ?? [])
        .where(
          (t) =>
              t.sourceAccountId == accountId ||
              t.destinationAccountId == accountId,
        )
        .toList();

    return FScaffold(
      header: FHeader.nested(
        title: Text(account.name),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
        suffixes: [
          FHeaderAction(
            icon: const Icon(Icons.edit),
            semanticsLabel: 'Edit account',
            onPress: () => context.push('/accounts/$accountId/edit'),
          ),
          if (!account.isArchived)
            FHeaderAction(
              icon: const Icon(Icons.archive),
              semanticsLabel: 'Archive account',
              onPress: () async {
                final ok = await showConfirmDialog(
                  context,
                  title: 'Archive account?',
                  message:
                      '${account.name} will be hidden from active accounts. '
                      'Transaction history is kept.',
                  confirmLabel: 'Archive',
                );
                if (!ok || !context.mounted) return;
                await ref.read(archiveAccountProvider)(accountId);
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
                    formatRupiah(balance),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${account.accountType.label}'
                    '${account.provider != null ? ' · ${account.provider}' : ''}',
                  ),
                  Text(
                    'Initial balance: ${formatRupiah(account.initialBalance)}',
                  ),
                  if (account.isArchived) const Text('Status: Archived'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Transactions',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          if (accountTxs.isEmpty && accountTransfers.isEmpty)
            const Text('No transactions for this account yet.')
          else
            ...accountTxs.map(
              (t) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FCard(
                  child: ListTile(
                    title: Text(
                      t.description ?? t.type.label,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(formatDate(t.transactionDate)),
                    trailing: Text(
                      '${t.type == TransactionType.income ? '+' : '-'}${formatRupiah(t.amount)}',
                    ),
                    onTap: () => context.push('/transactions/${t.id}/edit'),
                  ),
                ),
              ),
            ),
          ...accountTransfers.map(
            (tr) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FCard(
                child: ListTile(
                  title: Text(
                    tr.sourceAccountId == accountId
                        ? 'Transfer out'
                        : 'Transfer in',
                  ),
                  subtitle: Text(formatDate(tr.transferDate)),
                  trailing: Text(
                    '${tr.sourceAccountId == accountId ? '-' : '+'}${formatRupiah(tr.amount)}',
                  ),
                  onTap: () => context.push('/transfer/${tr.id}/edit'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
