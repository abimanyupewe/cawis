import '../enums/sync_status.dart';

class SyncMetadata {
  const SyncMetadata({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.syncStatus,
    this.syncedAt,
    required this.updatedAt,
  });

  final String id;
  final String entityType;
  final String entityId;
  final SyncStatus syncStatus;
  final DateTime? syncedAt;
  final DateTime updatedAt;
}
