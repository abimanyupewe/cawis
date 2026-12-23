enum PocketTransactionType {
  allocate('ALLOCATE'),
  withdraw('WITHDRAW'),
  moveIn('MOVE_IN'),
  moveOut('MOVE_OUT');

  const PocketTransactionType(this.dbValue);
  final String dbValue;

  static PocketTransactionType fromDb(String value) =>
      values.firstWhere((e) => e.dbValue == value);
}
