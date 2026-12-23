enum GoalStatus {
  active('ACTIVE'),
  completed('COMPLETED'),
  archived('ARCHIVED');

  const GoalStatus(this.dbValue);
  final String dbValue;

  static GoalStatus fromDb(String value) =>
      values.firstWhere((e) => e.dbValue == value);
}
