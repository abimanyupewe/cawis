enum PocketStatus {
  active('ACTIVE'),
  archived('ARCHIVED');

  const PocketStatus(this.dbValue);
  final String dbValue;

  static PocketStatus fromDb(String value) =>
      values.firstWhere((e) => e.dbValue == value);
}
