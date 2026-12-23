/// Validation helpers for financial writes. Throw [ArgumentError] on violation.
abstract final class FinancialValidators {
  static void amountPositive(int amount, {String name = 'amount'}) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, name, 'must be greater than zero');
    }
  }

  static void transfer({
    required String sourceAccountId,
    required String destinationAccountId,
    required int amount,
  }) {
    if (sourceAccountId == destinationAccountId) {
      throw ArgumentError('source and destination accounts must differ');
    }
    amountPositive(amount);
  }

  static void pocketWithdraw({
    required int amount,
    required int currentBalance,
  }) {
    amountPositive(amount);
    if (amount > currentBalance) {
      throw ArgumentError.value(
        amount,
        'amount',
        'exceeds pocket balance ($currentBalance)',
      );
    }
  }

  static void budget({
    required int amount,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    amountPositive(amount);
    if (endDate.isBefore(startDate)) {
      throw ArgumentError('endDate must not be before startDate');
    }
  }

  static void goalTarget(int targetAmount) =>
      amountPositive(targetAmount, name: 'targetAmount');
}
