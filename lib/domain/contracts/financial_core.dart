import '../services/financial_validators.dart';

abstract interface class FinancialCore {
  void validateAmount(int amount, {String name = 'amount'});
  void validateNonNegative(int amount, {String name = 'amount'});
  void validateTransfer({
    required String sourceAccountId,
    required String destinationAccountId,
    required int amount,
  });
  void validatePocketWithdraw({required int amount, required int balance});
  void validateBudget({
    required int amount,
    required DateTime startDate,
    required DateTime endDate,
  });
  void validateGoalTarget(int amount);
  void validateTransactionRefs({
    required String accountId,
    required bool accountExists,
    required bool accountDeleted,
    required bool accountArchived,
    required String? categoryId,
    required bool categoryExists,
    required bool categoryDeleted,
    required String? categoryType,
    required String transactionType,
  });
  String? normalizeOptionalText(String? value);
  String normalizeRequiredText(String value, {String name = 'name'});
}

class DartFinancialCore implements FinancialCore {
  const DartFinancialCore();

  @override
  void validateAmount(int amount, {String name = 'amount'}) =>
      FinancialValidators.amountPositive(amount, name: name);

  @override
  void validateNonNegative(int amount, {String name = 'amount'}) {
    if (amount < 0) {
      throw ArgumentError.value(amount, name, 'must not be negative');
    }
  }

  @override
  void validateTransfer({
    required String sourceAccountId,
    required String destinationAccountId,
    required int amount,
  }) => FinancialValidators.transfer(
    sourceAccountId: sourceAccountId,
    destinationAccountId: destinationAccountId,
    amount: amount,
  );

  @override
  void validatePocketWithdraw({required int amount, required int balance}) =>
      FinancialValidators.pocketWithdraw(
        amount: amount,
        currentBalance: balance,
      );

  @override
  void validateBudget({
    required int amount,
    required DateTime startDate,
    required DateTime endDate,
  }) => FinancialValidators.budget(
    amount: amount,
    startDate: startDate,
    endDate: endDate,
  );

  @override
  void validateGoalTarget(int amount) => FinancialValidators.goalTarget(amount);

  @override
  void validateTransactionRefs({
    required String accountId,
    required bool accountExists,
    required bool accountDeleted,
    required bool accountArchived,
    required String? categoryId,
    required bool categoryExists,
    required bool categoryDeleted,
    required String? categoryType,
    required String transactionType,
  }) {
    if (!accountExists || accountDeleted) {
      throw ArgumentError.value(accountId, 'accountId', 'account not found');
    }
    if (accountArchived) {
      throw ArgumentError.value(accountId, 'accountId', 'account is archived');
    }
    if (categoryId != null &&
        (!categoryExists ||
            categoryDeleted ||
            categoryType != transactionType)) {
      throw ArgumentError.value(
        categoryId,
        'categoryId',
        'category must match transaction type',
      );
    }
  }

  @override
  String? normalizeOptionalText(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }

  @override
  String normalizeRequiredText(String value, {String name = 'name'}) {
    final text = value.trim();
    if (text.isEmpty) {
      throw ArgumentError.value(value, name, 'must not be empty');
    }
    return text;
  }
}
