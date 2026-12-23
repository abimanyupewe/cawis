import 'package:drift/drift.dart';

import '../../domain/contracts/notification_review_repository.dart';
import '../../domain/entities/notification_review.dart';
import '../../domain/enums/notification_review_status.dart';
import '../../domain/enums/transaction_type.dart';
import '../database/app_database.dart';

class DriftNotificationReviewRepository
    implements NotificationReviewRepository {
  DriftNotificationReviewRepository(this._db);

  final AppDatabase _db;

  @override
  Future<List<NotificationReview>> getAll({
    NotificationReviewStatus? status,
  }) async {
    final query = _db.select(_db.notificationReviewsTable)
      ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]);
    if (status != null) {
      query.where((row) => row.reviewStatus.equals(status.dbValue));
    }
    return (await query.get()).map(_fromRow).toList();
  }

  @override
  Future<void> upsert(NotificationReview review) async {
    await _db
        .into(_db.notificationReviewsTable)
        .insertOnConflictUpdate(
          NotificationReviewsTableCompanion(
            id: Value(review.id),
            packageName: Value(review.packageName),
            parsedAmount: Value(review.parsedAmount),
            parsedType: Value(review.parsedType?.dbValue),
            parsedAccount: Value(review.parsedAccount),
            parsedDate: Value(review.parsedDate),
            reviewStatus: Value(review.reviewStatus.dbValue),
            errorReason: Value(review.errorReason),
            createdAt: Value(review.createdAt),
            updatedAt: Value(review.updatedAt),
          ),
        );
  }

  @override
  Future<void> setStatus(String id, NotificationReviewStatus status) async {
    await (_db.update(
      _db.notificationReviewsTable,
    )..where((row) => row.id.equals(id))).write(
      NotificationReviewsTableCompanion(
        reviewStatus: Value(status.dbValue),
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  NotificationReview _fromRow(NotificationReviewRow row) => NotificationReview(
    id: row.id,
    packageName: row.packageName,
    parsedAmount: row.parsedAmount,
    parsedType: row.parsedType == null
        ? null
        : TransactionType.fromDb(row.parsedType!),
    parsedAccount: row.parsedAccount,
    parsedDate: row.parsedDate,
    reviewStatus: NotificationReviewStatus.fromDb(row.reviewStatus),
    errorReason: row.errorReason,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}
