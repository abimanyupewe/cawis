import '../entities/budget.dart';
import '../entities/pocket_transaction.dart';
import '../entities/transaction.dart';
import '../entities/transfer_group.dart';
import '../enums/pocket_transaction_type.dart';
import '../enums/transaction_type.dart';

/// Pure business-rule calculations. No Flutter, DB, or network dependencies.
abstract final class FinanceCalculator {
  /// Saldo akun = saldo awal + income - expense + transfer masuk - transfer keluar.
  static int accountBalance({
    required String accountId,
    required int initialBalance,
    required Iterable<Transaction> transactions,
    required Iterable<TransferGroup> transfers,
  }) {
    var balance = initialBalance;
    for (final t in transactions) {
      if (t.deletedAt != null || t.accountId != accountId) continue;
      balance += t.type == TransactionType.income ? t.amount : -t.amount;
    }
    for (final tr in transfers) {
      if (tr.deletedAt != null) continue;
      if (tr.sourceAccountId == accountId) balance -= tr.amount;
      if (tr.destinationAccountId == accountId) balance += tr.amount;
    }
    return balance;
  }

  /// Total aset hanya dari saldo akun; Pocket dan Goal tidak ditambahkan lagi.
  static int totalAssets({
    required Iterable<String> accountIds,
    required Map<String, int> balances,
  }) => accountIds.fold(0, (sum, id) => sum + (balances[id] ?? 0));

  static int pocketBalance(Iterable<PocketTransaction> entries) {
    var balance = 0;
    for (final e in entries) {
      final positive =
          e.type == PocketTransactionType.allocate ||
          e.type == PocketTransactionType.moveIn;
      balance += positive ? e.amount : -e.amount;
    }
    return balance;
  }

  /// Pemakaian budget: transaksi EXPENSE kategori sama dalam rentang tanggal.
  static int budgetSpent({
    required Budget budget,
    required Iterable<Transaction> transactions,
  }) {
    var spent = 0;
    for (final t in transactions) {
      if (t.deletedAt != null || t.type != TransactionType.expense) continue;
      if (t.categoryId != budget.categoryId) continue;
      if (t.transactionDate.isBefore(budget.startDate)) continue;
      if (t.transactionDate.isAfter(budget.endDate)) continue;
      spent += t.amount;
    }
    return spent;
  }

  static int goalProgress(Iterable<int> contributionAmounts) =>
      contributionAmounts.fold(0, (sum, amount) => sum + amount);
}
