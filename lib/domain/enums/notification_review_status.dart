enum NotificationReviewStatus {
  pending('PENDING'),
  accepted('ACCEPTED'),
  dismissed('DISMISSED');

  const NotificationReviewStatus(this.dbValue);
  final String dbValue;

  static NotificationReviewStatus fromDb(String value) =>
      values.firstWhere((e) => e.dbValue == value);
}
