enum SyncStatus {
  localOnly('LOCAL_ONLY'),
  pendingSync('PENDING_SYNC'),
  synced('SYNCED'),
  syncFailed('SYNC_FAILED'),
  pendingDelete('PENDING_DELETE');

  const SyncStatus(this.dbValue);
  final String dbValue;

  static SyncStatus fromDb(String value) =>
      values.firstWhere((e) => e.dbValue == value);
}
