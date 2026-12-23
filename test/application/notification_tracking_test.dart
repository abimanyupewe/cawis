import 'package:cawis/application/services/notification_parser.dart';
import 'package:cawis/application/services/notification_processor.dart';
import 'package:cawis/application/use_cases/transaction_use_cases.dart';
import 'package:cawis/domain/entities/account.dart';
import 'package:cawis/domain/enums/account_type.dart';
import 'package:cawis/domain/enums/notification_review_status.dart';
import 'package:cawis/domain/enums/transaction_type.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/infrastructure/repositories/account_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/category_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/notification_review_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/transaction_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final receivedAt = DateTime.utc(2026, 12, 23, 10, 12);

  IncomingNotification event(String text) => IncomingNotification(
    id: 'notification',
    packageName: 'com.example.bank',
    title: 'Transaction notification',
    text: text,
    receivedAt: receivedAt,
  );

  test('parses supported expense, reviews uncertainty, and ignores OTP', () {
    final expense = NotificationParser.parse(event('Debit purchase Rp 25.000'));
    expect(expense.status, NotificationParseStatus.parsed);
    expect(expense.type, TransactionType.expense);
    expect(expense.amount, 25000);
    expect(
      NotificationParser.parse(event(r'Debit purchase $25')).status,
      NotificationParseStatus.review,
    );

    expect(
      NotificationParser.parse(event('Transaction completed')).status,
      NotificationParseStatus.review,
    );
    expect(
      NotificationParser.parse(event('Your OTP for transaction is 123456'))
          .status,
      NotificationParseStatus.ignored,
    );
    expect(
      NotificationParser.parse(event('Authentication verification code 123456'))
          .status,
      NotificationParseStatus.ignored,
    );
  });

  test(
    'saves valid notifications once and stores uncertain ones without raw text',
    () async {
      final db = AppDatabase.memory();
      addTearDown(db.close);
      final accounts = DriftAccountRepository(db);
      final transactions = DriftTransactionRepository(db);
      final reviews = DriftNotificationReviewRepository(db);
      final categories = DriftCategoryRepository(db);
      final now = DateTime.now().toUtc();
      await accounts.upsert(
        Account(
          id: 'account',
          name: 'Main',
          accountType: AccountType.bank,
          initialBalance: 0,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final processor = NotificationProcessor(
        accounts: accounts,
        transactions: transactions,
        reviews: reviews,
        createTransaction: CreateTransaction(
          transactions,
          accounts,
          categories,
          idGenerator: () => 'transaction',
        ),
      );
      final valid = event('Debit purchase Rp 25.000');

      expect(
        await processor.process(valid),
        NotificationProcessingResult.saved,
      );
      expect(
        await processor.process(valid),
        NotificationProcessingResult.duplicate,
      );
      expect((await transactions.getAll()).single.amount, 25000);
      expect(
        (await transactions.getAll()).single.source.dbValue,
        'NOTIFICATION',
      );

      final uncertain = event('Transaction completed. Raw bank detail.');
      expect(
        await processor.process(uncertain),
        NotificationProcessingResult.review,
      );
      final review = (await reviews.getAll(
        status: NotificationReviewStatus.pending,
      )).single;
      expect(review.errorReason, isNotNull);
      expect(review.id, NotificationParser.fingerprint(uncertain));
    },
  );
}
