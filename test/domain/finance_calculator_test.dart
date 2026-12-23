import 'package:cawis/domain/entities/budget.dart';
import 'package:cawis/domain/entities/pocket_transaction.dart';
import 'package:cawis/domain/entities/transaction.dart';
import 'package:cawis/domain/entities/transfer_group.dart';
import 'package:cawis/domain/enums/pocket_transaction_type.dart';
import 'package:cawis/domain/enums/transaction_source.dart';
import 'package:cawis/domain/enums/transaction_type.dart';
import 'package:cawis/domain/services/finance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 1, 10);

  Transaction tx({
    required String id,
    required String accountId,
    required TransactionType type,
    required int amount,
    String? categoryId,
    DateTime? date,
    DateTime? deletedAt,
  }) => Transaction(
    id: id,
    accountId: accountId,
    categoryId: categoryId,
    type: type,
    amount: amount,
    transactionDate: date ?? now,
    source: TransactionSource.manual,
    createdAt: now,
    updatedAt: now,
    deletedAt: deletedAt,
  );

  TransferGroup transfer({
    required String source,
    required String destination,
    required int amount,
    DateTime? deletedAt,
  }) => TransferGroup(
    id: '$source-$destination',
    sourceAccountId: source,
    destinationAccountId: destination,
    amount: amount,
    transferDate: now,
    createdAt: now,
    updatedAt: now,
    deletedAt: deletedAt,
  );

  test('accountBalance combines income, expense, and transfers', () {
    final transactions = [
      tx(id: '1', accountId: 'a', type: TransactionType.income, amount: 20000),
      tx(id: '2', accountId: 'a', type: TransactionType.expense, amount: 30000),
      tx(
        id: '3',
        accountId: 'a',
        type: TransactionType.expense,
        amount: 999,
        deletedAt: now,
      ),
      tx(
        id: '4',
        accountId: 'other',
        type: TransactionType.income,
        amount: 5000,
      ),
    ];
    final transfers = [
      transfer(source: 'a', destination: 'b', amount: 40000),
      transfer(source: 'a', destination: 'c', amount: 10000, deletedAt: now),
    ];

    expect(
      FinanceCalculator.accountBalance(
        accountId: 'a',
        initialBalance: 100000,
        transactions: transactions,
        transfers: transfers,
      ),
      50000,
    );
  });

  test('totalAssets sums account balances only', () {
    expect(
      FinanceCalculator.totalAssets(
        accountIds: ['a', 'b'],
        balances: {'a': 50000, 'b': 90000},
      ),
      140000,
    );
  });

  test('pocketBalance treats allocate/moveIn positive and others negative', () {
    PocketTransaction entry(
      String id,
      PocketTransactionType type,
      int amount,
    ) => PocketTransaction(
      id: id,
      pocketId: 'p',
      type: type,
      amount: amount,
      createdAt: now,
    );
    expect(
      FinanceCalculator.pocketBalance([
        entry('1', PocketTransactionType.allocate, 100000),
        entry('2', PocketTransactionType.withdraw, 20000),
        entry('3', PocketTransactionType.moveOut, 30000),
      ]),
      50000,
    );
  });

  test('budgetSpent filters by category, type, date, and deletion', () {
    final budget = Budget(
      id: 'b',
      categoryId: 'food',
      amount: 500000,
      startDate: DateTime.utc(2026, 1, 1),
      endDate: DateTime.utc(2026, 1, 31),
      createdAt: now,
      updatedAt: now,
    );
    final spent = FinanceCalculator.budgetSpent(
      budget: budget,
      transactions: [
        tx(
          id: '1',
          accountId: 'a',
          categoryId: 'food',
          type: TransactionType.expense,
          amount: 200000,
          date: DateTime.utc(2026, 1, 15),
        ),
        tx(
          id: '2',
          accountId: 'a',
          categoryId: 'food',
          type: TransactionType.expense,
          amount: 100000,
          date: DateTime.utc(2026, 2, 1),
        ),
        tx(
          id: '3',
          accountId: 'a',
          categoryId: 'food',
          type: TransactionType.income,
          amount: 50000,
          date: DateTime.utc(2026, 1, 15),
        ),
        tx(
          id: '4',
          accountId: 'a',
          categoryId: 'other',
          type: TransactionType.expense,
          amount: 70000,
          date: DateTime.utc(2026, 1, 15),
        ),
      ],
    );

    expect(spent, 200000);
  });

  test('goalProgress sums contributions', () {
    expect(FinanceCalculator.goalProgress([250000, 100000]), 350000);
  });
}
