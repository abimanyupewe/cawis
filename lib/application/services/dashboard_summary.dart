import '../../domain/entities/pocket.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/entities/transfer_group.dart';
import '../../domain/enums/transaction_type.dart';

/// Income/expense totals for an inclusive local-date period.
abstract final class DashboardCalculator {
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static ({int income, int expense}) incomeExpense({
    required Iterable<Transaction> transactions,
    required DateTime from,
    required DateTime to,
  }) {
    final start = dateOnly(from);
    final end = dateOnly(to);
    var income = 0;
    var expense = 0;
    for (final t in transactions) {
      if (t.deletedAt != null) continue;
      final day = dateOnly(t.transactionDate.toLocal());
      if (day.isBefore(start) || day.isAfter(end)) continue;
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return (income: income, expense: expense);
  }
}

class DashboardSummary {
  const DashboardSummary({
    required this.totalBalance,
    required this.pockets,
    required this.recentEntries,
  });

  /// Total balance of active accounts only; pocket balances are excluded.
  final int totalBalance;
  final List<PocketBalance> pockets;
  final List<DashboardEntry> recentEntries;
}

class PocketBalance {
  const PocketBalance({required this.pocket, required this.balance});

  final Pocket pocket;
  final int balance;
}

class DashboardEntry {
  const DashboardEntry.transaction(this.transaction) : transfer = null;
  const DashboardEntry.transfer(this.transfer) : transaction = null;

  final Transaction? transaction;
  final TransferGroup? transfer;

  DateTime get date => transaction?.transactionDate ?? transfer!.transferDate;
}
