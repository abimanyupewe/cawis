import '../../domain/entities/transaction.dart';
import '../../domain/enums/transaction_type.dart';

class ReportSummary {
  const ReportSummary({required this.income, required this.expense});

  final int income;
  final int expense;

  int get cashflow => income - expense;
}

class CategoryExpense {
  const CategoryExpense({required this.categoryId, required this.amount});

  final String? categoryId;
  final int amount;
}

/// Report calculations. Transfers are separate entities and never counted.
abstract final class ReportCalculator {
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static ({DateTime from, DateTime to}) monthRange(DateTime month) => (
    from: DateTime(month.year, month.month, 1),
    to: DateTime(month.year, month.month + 1, 0),
  );

  static Iterable<Transaction> _eligible(
    Iterable<Transaction> transactions,
    DateTime from,
    DateTime to,
  ) {
    final start = dateOnly(from);
    final end = dateOnly(to);
    return transactions.where((t) {
      if (t.deletedAt != null) return false;
      final day = dateOnly(t.transactionDate.toLocal());
      return !day.isBefore(start) && !day.isAfter(end);
    });
  }

  static ReportSummary summary({
    required Iterable<Transaction> transactions,
    required DateTime from,
    required DateTime to,
  }) {
    var income = 0;
    var expense = 0;
    for (final t in _eligible(transactions, from, to)) {
      if (t.type == TransactionType.income) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }
    return ReportSummary(income: income, expense: expense);
  }

  static List<CategoryExpense> expenseByCategory({
    required Iterable<Transaction> transactions,
    required DateTime from,
    required DateTime to,
  }) {
    final totals = <String?, int>{};
    for (final t in _eligible(transactions, from, to)) {
      if (t.type != TransactionType.expense) continue;
      totals.update(
        t.categoryId,
        (v) => v + t.amount,
        ifAbsent: () => t.amount,
      );
    }
    final result = [
      for (final entry in totals.entries)
        CategoryExpense(categoryId: entry.key, amount: entry.value),
    ]..sort((a, b) => b.amount.compareTo(a.amount));
    return result;
  }
}
