import '../entities/notification_review.dart';
import '../enums/notification_review_status.dart';

abstract interface class NotificationReviewRepository {
  Future<List<NotificationReview>> getAll({
    NotificationReviewStatus? status,
  });
  Future<void> upsert(NotificationReview review);
  Future<void> setStatus(String id, NotificationReviewStatus status);
}
