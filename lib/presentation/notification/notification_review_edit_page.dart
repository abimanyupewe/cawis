import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/di/use_case_providers.dart';
import '../../core/di/providers.dart';
import '../../domain/entities/account.dart';
import '../../domain/entities/notification_review.dart';
import '../../domain/enums/notification_review_status.dart';
import '../../domain/enums/transaction_type.dart';
import '../state_providers.dart';
import '../widgets/error_text.dart';

class NotificationReviewEditPage extends ConsumerWidget {
  const NotificationReviewEditPage({super.key, required this.reviewId});

  final String reviewId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(notificationReviewsProvider);
    return reviews.when(
      loading: () => const FScaffold(child: Center(child: FCircularProgress())),
      error: (error, stack) => FScaffold(child: Center(child: Text('$error'))),
      data: (items) {
        final review = items.where((item) => item.id == reviewId).firstOrNull;
        if (review == null) {
          return FScaffold(
            header: FHeader.nested(
              title: const Text('Review transaction'),
              prefixes: [FHeaderAction.back(onPress: () => context.pop())],
            ),
            child: const Center(
              child: Text('This review is no longer pending.'),
            ),
          );
        }
        final accounts = ref.watch(accountsProvider).value ?? const [];
        return _ReviewForm(
          key: ValueKey(review.id),
          review: review,
          accounts: accounts
              .where(
                (account) => !account.isArchived && account.deletedAt == null,
              )
              .toList(),
        );
      },
    );
  }
}

class _ReviewForm extends ConsumerStatefulWidget {
  const _ReviewForm({super.key, required this.review, required this.accounts});

  final NotificationReview review;
  final List<Account> accounts;

  @override
  ConsumerState<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends ConsumerState<_ReviewForm> {
  late final TextEditingController _amount;
  late TransactionType _type;
  String? _accountId;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: widget.review.parsedAmount?.toString() ?? '',
    );
    _type = widget.review.parsedType ?? TransactionType.expense;
    _accountId = widget.accounts.length == 1 ? widget.accounts.single.id : null;
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = int.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0 || _accountId == null) {
      setState(() => _error = 'Enter an amount and choose an account.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final transactions = ref.read(transactionRepositoryProvider);
      final alreadySaved = (await transactions.getAll(includeDeleted: true))
          .any(
            (transaction) => transaction.externalReference == widget.review.id,
          );
      if (!alreadySaved) {
        await ref.read(createTransactionProvider)(
          accountId: _accountId!,
          type: _type,
          amount: amount,
          description:
              'Reviewed notification from ${widget.review.packageName}',
          transactionDate: widget.review.parsedDate,
          source: .notification,
          externalReference: widget.review.id,
        );
      }
      await ref
          .read(notificationReviewRepositoryProvider)
          .setStatus(widget.review.id, NotificationReviewStatus.accepted);
      invalidateFinanceData(ref);
      ref.invalidate(notificationReviewsProvider);
      if (mounted) context.pop();
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accountItems = {
      for (final account in widget.accounts) account.name: account.id,
    };
    return FScaffold(
      header: FHeader.nested(
        title: const Text('Review transaction'),
        prefixes: [FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text('Source: ${widget.review.packageName}'),
          const SizedBox(height: 12),
          FTextField(
            control: FTextFieldControl.managed(controller: _amount),
            label: const Text('Amount (Rupiah)'),
            keyboardType: const TextInputType.numberWithOptions(signed: false),
          ),
          const SizedBox(height: 12),
          FSelect<TransactionType>(
            items: const {
              'Expense': TransactionType.expense,
              'Income': TransactionType.income,
            },
            control: FSelectControl.managed(
              initial: _type,
              onChange: (value) {
                if (value != null) _type = value;
              },
            ),
            label: const Text('Transaction type'),
          ),
          const SizedBox(height: 12),
          if (accountItems.isNotEmpty)
            FSelect<String>(
              items: accountItems,
              control: FSelectControl.managed(
                initial: _accountId,
                onChange: (value) => _accountId = value,
              ),
              label: const Text('Account'),
            )
          else
            const Text('Create an active account before reviewing this item.'),
          const SizedBox(height: 16),
          ErrorText(_error),
          FButton(
            onPress: _saving || accountItems.isEmpty ? null : _save,
            child: Text(_saving ? 'Saving...' : 'Save transaction'),
          ),
        ],
      ),
    );
  }
}
