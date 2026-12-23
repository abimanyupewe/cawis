import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/currency.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transfer_group.dart';
import '../../domain/enums/transaction_type.dart';
import '../state_providers.dart';
import '../widgets/common.dart';
import '../widgets/labels.dart';

class _Entry {
  const _Entry.transaction(this.transaction) : transfer = null;
  const _Entry.transfer(this.transfer) : transaction = null;

  final Transaction? transaction;
  final TransferGroup? transfer;

  DateTime get date => transaction?.transactionDate ?? transfer!.transferDate;
}

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  final _searchController = TextEditingController();
  String _typeFilter = 'all';
  String _accountFilter = '';
  String _categoryFilter = '';
  DateTime? _from;
  DateTime? _to;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  bool _matchesDate(DateTime date) {
    final day = _dateOnly(date.toLocal());
    if (_from != null && day.isBefore(_dateOnly(_from!))) return false;
    if (_to != null && day.isAfter(_dateOnly(_to!))) return false;
    return true;
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _from : _to) ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _from = picked;
      } else {
        _to = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).value ?? [];
    final categories = ref.watch(categoriesProvider).value ?? [];
    final transactions = ref.watch(transactionsProvider);
    final transfers = ref.watch(transfersProvider);

    final accountMap = {for (final a in accounts) a.id: a};
    final categoryMap = {for (final c in categories) c.id: c};

    final entries = <_Entry>[
      for (final t in transactions.value ?? []) _Entry.transaction(t),
      for (final t in transfers.value ?? []) _Entry.transfer(t),
    ]..sort((a, b) => b.date.compareTo(a.date));

    final search = _searchController.text.trim().toLowerCase();
    final filtered = entries.where((entry) {
      final tx = entry.transaction;
      final tr = entry.transfer;
      final typeOk = switch (_typeFilter) {
        'income' => tx?.type == TransactionType.income,
        'expense' => tx?.type == TransactionType.expense,
        'transfer' => tr != null,
        _ => true,
      };
      if (!typeOk) return false;
      if (_accountFilter.isNotEmpty) {
        final ok =
            tx?.accountId == _accountFilter ||
            (tr != null &&
                (tr.sourceAccountId == _accountFilter ||
                    tr.destinationAccountId == _accountFilter));
        if (!ok) return false;
      }
      if (_categoryFilter.isNotEmpty && tx?.categoryId != _categoryFilter) {
        return false;
      }
      if (!_matchesDate(entry.date)) return false;
      if (search.isNotEmpty) {
        final haystack = [
          tx?.description ?? '',
          tr?.note ?? '',
          if (tx?.categoryId != null) categoryMap[tx!.categoryId]?.name ?? '',
          if (tx != null) accountMap[tx.accountId]?.name ?? '',
          if (tr != null) accountMap[tr.sourceAccountId]?.name ?? '',
          if (tr != null) accountMap[tr.destinationAccountId]?.name ?? '',
        ].join(' ').toLowerCase();
        if (!haystack.contains(search)) return false;
      }
      return true;
    }).toList();

    return FScaffold(
      header: FHeader(
        title: const Text(
          'Transactions',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        suffixes: [
          FHeaderAction(
            icon: const Icon(Icons.add),
            semanticsLabel: 'Add income',
            onPress: () => context.push('/transactions/new?type=INCOME'),
          ),
          FHeaderAction(
            icon: const Icon(Icons.remove),
            semanticsLabel: 'Add expense',
            onPress: () => context.push('/transactions/new?type=EXPENSE'),
          ),
          FHeaderAction(
            icon: const Icon(Icons.swap_horiz),
            semanticsLabel: 'Add transfer',
            onPress: () => context.push('/transfer/new'),
          ),
        ],
      ),
      child: RefreshIndicator(
        onRefresh: () async => invalidateFinanceData(ref),
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            FTextField(
              control: FTextFieldControl.managed(
                controller: _searchController,
                onChange: (_) => setState(() {}),
              ),
              label: const Text('Search'),
              hint: 'Description, note, account, category',
              clearable: (value) => value.text.isNotEmpty,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SizedBox(
                  width: 160,
                  child: FSelect<String>(
                    items: const {
                      'All types': 'all',
                      'Income': 'income',
                      'Expense': 'expense',
                      'Transfer': 'transfer',
                    },
                    control: FSelectControl.managed(
                      initial: _typeFilter,
                      onChange: (v) => setState(() => _typeFilter = v ?? 'all'),
                    ),
                    label: const Text('Type'),
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: FSelect<String>(
                    items: {
                      'All accounts': '',
                      for (final a in accountMap.values) a.name: a.id,
                    },
                    control: FSelectControl.managed(
                      initial: _accountFilter,
                      onChange: (v) => setState(() => _accountFilter = v ?? ''),
                    ),
                    label: const Text('Account'),
                  ),
                ),
                SizedBox(
                  width: 180,
                  child: FSelect<String>(
                    items: {
                      'All categories': '',
                      for (final c in categoryMap.values)
                        '${c.name} (${c.type.label})': c.id,
                    },
                    control: FSelectControl.managed(
                      initial: _categoryFilter,
                      onChange: (v) =>
                          setState(() => _categoryFilter = v ?? ''),
                    ),
                    label: const Text('Category'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FButton(
                    variant: .outline,
                    size: .sm,
                    onPress: () => _pickDate(isFrom: true),
                    child: Text(
                      _from == null ? 'From date' : formatDate(_from!),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FButton(
                    variant: .outline,
                    size: .sm,
                    onPress: () => _pickDate(isFrom: false),
                    child: Text(_to == null ? 'To date' : formatDate(_to!)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (transactions.isLoading && transfers.isLoading)
              const Center(child: FCircularProgress())
            else if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Text('No transactions found.')),
              )
            else
              for (final entry in filtered)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _EntryCard(
                    entry: entry,
                    accountMap: accountMap,
                    categoryMap: categoryMap,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.entry,
    required this.accountMap,
    required this.categoryMap,
  });

  final _Entry entry;
  final Map<String, Account> accountMap;
  final Map<String, Category> categoryMap;

  @override
  Widget build(BuildContext context) {
    final tx = entry.transaction;
    final tr = entry.transfer;
    String title;
    String subtitle;
    String amount;
    Color color;
    VoidCallback onTap;

    if (tx != null) {
      final isIncome = tx.type == TransactionType.income;
      final categoryName = tx.categoryId == null
          ? null
          : categoryMap[tx.categoryId]?.name;
      title = tx.description ?? categoryName ?? tx.type.label;
      subtitle = [
        formatDate(tx.transactionDate),
        tx.type.label,
        ?categoryName,
        accountMap[tx.accountId]?.name ?? '-',
        if (tx.source == .notification) 'Auto',
      ].join(' · ');
      amount = '${isIncome ? '+' : '-'}${formatRupiah(tx.amount)}';
      color = isIncome ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
      onTap = () => context.push('/transactions/${tx.id}/edit');
    } else {
      final source = accountMap[tr!.sourceAccountId]?.name ?? '-';
      final dest = accountMap[tr.destinationAccountId]?.name ?? '-';
      title = tr.note?.isNotEmpty ?? false
          ? tr.note!
          : 'Transfer $source → $dest';
      subtitle =
          '${formatDate(tr.transferDate)} · $source → $dest'
          '${tr.note != null && tr.note!.isNotEmpty ? ' · ${tr.note}' : ''}';
      amount = formatRupiah(tr.amount);
      color = const Color(0xFF2563EB);
      onTap = () => context.push('/transfer/${tr.id}/edit');
    }

    return FCard(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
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
                amount,
                style: TextStyle(fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
