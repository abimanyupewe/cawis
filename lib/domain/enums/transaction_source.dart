enum TransactionSource {
  manual('MANUAL'),
  notification('NOTIFICATION');

  const TransactionSource(this.dbValue);
  final String dbValue;

  static TransactionSource fromDb(String value) =>
      values.firstWhere((e) => e.dbValue == value);
}
