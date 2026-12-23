import '../enums/notification_review_status.dart';
import '../enums/transaction_type.dart';

class NotificationReview {
  const NotificationReview({
    required this.id,
    required this.packageName,
    this.parsedAmount,
    this.parsedType,
    this.parsedAccount,
    this.parsedDate,
    this.reviewStatus = NotificationReviewStatus.pending,
    this.errorReason,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String packageName;
  final int? parsedAmount;
  final TransactionType? parsedType;
  final String? parsedAccount;
  final DateTime? parsedDate;
  final NotificationReviewStatus reviewStatus;
  final String? errorReason;
  final DateTime createdAt;
  final DateTime updatedAt;
}
