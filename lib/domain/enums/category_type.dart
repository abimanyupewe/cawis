enum CategoryType {
  income('INCOME'),
  expense('EXPENSE');

  const CategoryType(this.dbValue);
  final String dbValue;

  static CategoryType fromDb(String value) =>
      values.firstWhere((e) => e.dbValue == value);
}
