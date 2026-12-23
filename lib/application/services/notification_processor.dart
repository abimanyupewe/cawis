import '../../domain/contracts/account_repository.dart';
import '../../domain/contracts/notification_review_repository.dart';
import '../../domain/contracts/transaction_repository.dart';
import '../../domain/entities/notification_review.dart';
import '../../domain/enums/notification_review_status.dart';
import '../../domain/enums/transaction_source.dart';
import 'notification_parser.dart';
import '../use_cases/transaction_use_cases.dart';

enum NotificationProcessingResult { ignored, saved, review, duplicate }

class NotificationProcessor {
  const NotificationProcessor({
    required this.accounts,
    required this.transactions,
    required this.reviews,
    required this.createTransaction,
  });

  final AccountRepository accounts;
  final TransactionRepository transactions;
  final NotificationReviewRepository reviews;
  final CreateTransaction createTransaction;

  Future<NotificationProcessingResult> process(
    IncomingNotification event,
  ) async {
    final parsed = NotificationParser.parse(event);
    if (parsed.status == NotificationParseStatus.ignored) {
      return NotificationProcessingResult.ignored;
    }

    final fingerprint = NotificationParser.fingerprint(event);
    final saved = await transactions.getAll(includeDeleted: true);
    if (saved.any(
      (transaction) => transaction.externalReference == fingerprint,
    )) {
      return NotificationProcessingResult.duplicate;
    }
    final previousReviews = await reviews.getAll();
    if (previousReviews.any((review) => review.id == fingerprint)) {
      return NotificationProcessingResult.duplicate;
    }

    final activeAccounts = await accounts.getAll();
    if (parsed.status == NotificationParseStatus.parsed &&
        activeAccounts.length == 1) {
      await createTransaction(
        accountId: activeAccounts.single.id,
        type: parsed.type!,
        amount: parsed.amount!,
        description: 'Automatic notification transaction',
        transactionDate: event.receivedAt,
        source: TransactionSource.notification,
        externalReference: fingerprint,
      );
      return NotificationProcessingResult.saved;
    }

    final reason =
        parsed.reason ??
        switch (activeAccounts.length) {
          0 => 'Add an active account before automatic tracking can save transactions.',
          _ => 'Choose the account for this transaction.',
        };
    final now = DateTime.now().toUtc();
    await reviews.upsert(
      NotificationReview(
        id: fingerprint,
        packageName: event.packageName,
        parsedAmount: parsed.amount,
        parsedType: parsed.type,
        parsedDate: event.receivedAt,
        errorReason: reason,
        createdAt: now,
        updatedAt: now,
        reviewStatus: NotificationReviewStatus.pending,
      ),
    );
    return NotificationProcessingResult.review;
  }
}
