import '../../domain/entities/budget.dart';
import '../../domain/entities/pocket_transaction.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transfer_group.dart';
import '../../domain/services/finance_calculator.dart';
import '../../src/rust/api/finance.dart' as rust;
import '../../src/rust/frb_generated.dart';

abstract final class RustFinance {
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
}
