import '../../domain/contracts/financial_core.dart';
import '../../domain/entities/budget.dart';
import '../../domain/entities/pocket_transaction.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transfer_group.dart';
import '../../domain/services/finance_calculator.dart';
import '../../domain/services/financial_validators.dart';
import '../../src/rust/api/finance.dart' as rust;
import '../../src/rust/frb_generated.dart';

class RustFinance implements FinancialCore {
  const RustFinance();

  static bool _initialized = false;

  static Future<void> initialize() async {
    await RustLib.init();
    _initialized = true;
  }

  static int accountBalance({
    required String accountId,
    required int initialBalance,
    required Iterable<Transaction> transactions,
    required Iterable<TransferGroup> transfers,
  }) {
    if (!_initialized) {
      return FinanceCalculator.accountBalance(
        accountId: accountId,
        initialBalance: initialBalance,
        transactions: transactions,
        transfers: transfers,
      );
    }

    final transactionList = transactions.toList(growable: false);
    final transferList = transfers.toList(growable: false);
    return rust.accountBalance(
      accountId: accountId,
      initialBalance: initialBalance,
      transactionAccountIds: transactionList.map((t) => t.accountId).toList(),
      transactionAmounts: transactionList.map((t) => t.amount).toList(),
      transactionTypes: transactionList.map((t) => t.type.dbValue).toList(),
      transactionDeleted: transactionList
          .map((t) => t.deletedAt != null)
          .toList(),
      transferSources: transferList.map((t) => t.sourceAccountId).toList(),
      transferDestinations: transferList
          .map((t) => t.destinationAccountId)
          .toList(),
      transferAmounts: transferList.map((t) => t.amount).toList(),
      transferDeleted: transferList.map((t) => t.deletedAt != null).toList(),
    );
  }

  static int pocketBalance(Iterable<PocketTransaction> entries) {
    if (!_initialized) return FinanceCalculator.pocketBalance(entries);
    final list = entries.toList(growable: false);
    return rust.pocketBalance(
      types: list.map((entry) => entry.type.dbValue).toList(),
      amounts: list.map((entry) => entry.amount).toList(),
    );
  }

  static int budgetSpent({
    required Budget budget,
    required Iterable<Transaction> transactions,
  }) {
    if (!_initialized) {
      return FinanceCalculator.budgetSpent(
        budget: budget,
        transactions: transactions,
      );
    }
    final list = transactions.toList(growable: false);
    return rust.budgetSpent(
      categoryId: budget.categoryId,
      startMicros: budget.startDate.toUtc().microsecondsSinceEpoch,
      endMicros: budget.endDate.toUtc().microsecondsSinceEpoch,
      transactionCategoryIds: list.map((t) => t.categoryId).toList(),
      transactionTypes: list.map((t) => t.type.dbValue).toList(),
      transactionAmounts: list.map((t) => t.amount).toList(),
      transactionDatesMicros: list
          .map((t) => t.transactionDate.toUtc().microsecondsSinceEpoch)
          .toList(),
      transactionDeleted: list.map((t) => t.deletedAt != null).toList(),
    );
  }

  static int totalAssets({
    required Iterable<String> accountIds,
    required Map<String, int> balances,
  }) {
    if (!_initialized) {
      return FinanceCalculator.totalAssets(
        accountIds: accountIds,
        balances: balances,
      );
    }
    return rust.totalAssets(
      activeAccountIds: accountIds.toList(growable: false),
      balanceAccountIds: balances.keys.toList(growable: false),
      balances: balances.values.toList(growable: false),
    );
  }

  @override
  void validateAmount(int amount, {String name = 'amount'}) {
    if (!_initialized) {
      FinancialValidators.amountPositive(amount, name: name);
      return;
    }
    final error = rust.validateAmountPositive(amount: amount);
    if (error != null) throw ArgumentError.value(amount, name, error);
  }

  @override
  void validateNonNegative(int amount, {String name = 'amount'}) {
    if (!_initialized) {
      const DartFinancialCore().validateNonNegative(amount, name: name);
      return;
    }
    final error = rust.validateNonNegative(amount: amount);
    if (error != null) throw ArgumentError.value(amount, name, error);
  }

  @override
  void validateTransfer({
    required String sourceAccountId,
    required String destinationAccountId,
    required int amount,
  }) {
    if (!_initialized) {
      FinancialValidators.transfer(
        sourceAccountId: sourceAccountId,
        destinationAccountId: destinationAccountId,
        amount: amount,
      );
      return;
    }
    final error = rust.validateTransfer(
      sourceAccountId: sourceAccountId,
      destinationAccountId: destinationAccountId,
      amount: amount,
    );
    if (error != null) throw ArgumentError(error);
  }

  @override
  void validatePocketWithdraw({required int amount, required int balance}) {
    if (!_initialized) {
      FinancialValidators.pocketWithdraw(
        amount: amount,
        currentBalance: balance,
      );
      return;
    }
    final error = rust.validatePocketWithdraw(
      amount: amount,
      currentBalance: balance,
    );
    if (error != null) throw ArgumentError.value(amount, 'amount', error);
  }

  @override
  void validateBudget({
    required int amount,
    required DateTime startDate,
    required DateTime endDate,
  }) {
    if (!_initialized) {
      FinancialValidators.budget(
        amount: amount,
        startDate: startDate,
        endDate: endDate,
      );
      return;
    }
    final error = rust.validateBudget(
      amount: amount,
      startMicros: startDate.toUtc().microsecondsSinceEpoch,
      endMicros: endDate.toUtc().microsecondsSinceEpoch,
    );
    if (error != null) throw ArgumentError(error);
  }

  @override
  void validateGoalTarget(int amount) {
    if (!_initialized) {
      FinancialValidators.goalTarget(amount);
      return;
    }
    final error = rust.validateGoalTarget(targetAmount: amount);
    if (error != null) throw ArgumentError.value(amount, 'targetAmount', error);
  }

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
    if (!_initialized) {
      const DartFinancialCore().validateTransactionRefs(
        accountId: accountId,
        accountExists: accountExists,
        accountDeleted: accountDeleted,
        accountArchived: accountArchived,
        categoryId: categoryId,
        categoryExists: categoryExists,
        categoryDeleted: categoryDeleted,
        categoryType: categoryType,
        transactionType: transactionType,
      );
      return;
    }
    final error = rust.validateTransactionRefs(
      accountExists: accountExists,
      accountDeleted: accountDeleted,
      accountArchived: accountArchived,
      categoryId: categoryId,
      categoryExists: categoryExists,
      categoryDeleted: categoryDeleted,
      categoryType: categoryType,
      transactionType: transactionType,
    );
    if (error == 'account not found') {
      throw ArgumentError.value(accountId, 'accountId', error);
    }
    if (error == 'account is archived') {
      throw ArgumentError.value(accountId, 'accountId', error);
    }
    if (error != null) {
      throw ArgumentError.value(categoryId, 'categoryId', error);
    }
  }

  @override
  String? normalizeOptionalText(String? value) => !_initialized
      ? const DartFinancialCore().normalizeOptionalText(value)
      : rust.normalizeOptionalText(value: value);

  @override
  String normalizeRequiredText(String value, {String name = 'name'}) {
    if (!_initialized) {
      return const DartFinancialCore().normalizeRequiredText(value, name: name);
    }
    final normalized = rust.normalizeRequiredText(value: value);
    if (normalized == null) {
      throw ArgumentError.value(value, name, 'must not be empty');
    }
    return normalized;
  }
}
