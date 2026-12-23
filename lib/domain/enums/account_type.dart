enum AccountType {
  bank('BANK'),
  eWallet('E_WALLET'),
  cash('CASH'),
  other('OTHER');

  const AccountType(this.dbValue);
  final String dbValue;

  static AccountType fromDb(String value) =>
      values.firstWhere((e) => e.dbValue == value);
}
