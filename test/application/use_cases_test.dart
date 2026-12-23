import 'package:cawis/application/use_cases/account_use_cases.dart';
import 'package:cawis/application/use_cases/category_use_cases.dart';
import 'package:cawis/application/use_cases/transaction_use_cases.dart';
import 'package:cawis/application/use_cases/transfer_use_cases.dart';
import 'package:cawis/domain/enums/account_type.dart';
import 'package:cawis/domain/enums/category_type.dart';
import 'package:cawis/domain/enums/transaction_type.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/infrastructure/repositories/account_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/category_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/transaction_repository_impl.dart';
import 'package:cawis/infrastructure/repositories/transfer_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftAccountRepository accounts;
  late DriftCategoryRepository categories;
  late DriftTransactionRepository transactions;
  late DriftTransferRepository transfers;

  setUp(() {
    db = AppDatabase.memory();
    accounts = DriftAccountRepository(db);
    categories = DriftCategoryRepository(db);
    transactions = DriftTransactionRepository(db);
    transfers = DriftTransferRepository(db);
  });

  tearDown(() => db.close());

  test('create account validates name and initial balance', () async {
    final createAccount = CreateAccount(accounts);
    final account = await createAccount(
      name: '  BCA  ',
      accountType: AccountType.bank,
      provider: 'BCA',
      initialBalance: 100000,
    );
    expect(account.name, 'BCA');
    expect(await accounts.getBalance(account.id), 100000);

    expect(
      () => createAccount(
        name: ' ',
        accountType: AccountType.cash,
        initialBalance: 0,
      ),
      throwsArgumentError,
    );
    expect(
      () => createAccount(
        name: 'Wallet',
        accountType: AccountType.cash,
        initialBalance: -1,
      ),
      throwsArgumentError,
    );
  });

  test('transaction must match category type and active account', () async {
    final createAccount = CreateAccount(accounts);
    final account = await createAccount(
      name: 'BCA',
      accountType: AccountType.bank,
      initialBalance: 100000,
    );
    final createCategory = CreateCategory(categories);
    final food = await createCategory(name: 'Food', type: CategoryType.expense);
    final createTransaction = CreateTransaction(
      transactions,
      accounts,
      categories,
    );

    final tx = await createTransaction(
      accountId: account.id,
      categoryId: food.id,
      type: TransactionType.expense,
      amount: 25000,
      description: 'Lunch',
    );
    expect(await accounts.getBalance(account.id), 75000);

    expect(
      () => createTransaction(
        accountId: account.id,
        categoryId: food.id,
        type: TransactionType.income,
        amount: 1000,
      ),
      throwsArgumentError,
    );
    expect(
      () => createTransaction(
        accountId: 'missing',
        type: TransactionType.income,
        amount: 1000,
      ),
      throwsArgumentError,
    );

    await transactions.softDelete(tx.id);
    expect(await accounts.getBalance(account.id), 100000);
  });

  test('deleting category in use is rejected', () async {
    final account = await CreateAccount(accounts)(
      name: 'BCA',
      accountType: AccountType.bank,
      initialBalance: 0,
    );
    final category = await CreateCategory(categories)(
      name: 'Food',
      type: CategoryType.expense,
    );
    await CreateTransaction(transactions, accounts, categories)(
      accountId: account.id,
      categoryId: category.id,
      type: TransactionType.expense,
      amount: 10000,
    );

    final deleteCategory = DeleteCategory(categories, transactions);
    expect(() => deleteCategory(category.id), throwsArgumentError);
    expect(await categories.getById(category.id), isNotNull);
  });

  test('transfer updates both balances and rejects same account', () async {
    final createAccount = CreateAccount(accounts);
    final a = await createAccount(
      name: 'BCA',
      accountType: AccountType.bank,
      initialBalance: 500000,
    );
    final b = await createAccount(
      name: 'Cash',
      accountType: AccountType.cash,
      initialBalance: 100000,
    );
    final createTransfer = CreateTransfer(transfers, accounts);

    final tr = await createTransfer(
      sourceAccountId: a.id,
      destinationAccountId: b.id,
      amount: 150000,
      note: 'Top up',
    );
    expect(await accounts.getBalance(a.id), 350000);
    expect(await accounts.getBalance(b.id), 250000);

    expect(
      () => createTransfer(
        sourceAccountId: a.id,
        destinationAccountId: a.id,
        amount: 1000,
      ),
      throwsArgumentError,
    );

    final updated = await UpdateTransfer(transfers, accounts)(
      tr,
      sourceAccountId: a.id,
      destinationAccountId: b.id,
      amount: 50000,
    );
    expect(updated.amount, 50000);
    expect(await accounts.getBalance(a.id), 450000);
    expect(await accounts.getBalance(b.id), 150000);

    await DeleteTransfer(transfers)(tr.id);
    expect(await accounts.getBalance(a.id), 500000);
    expect(await accounts.getBalance(b.id), 100000);
  });

  test('transfer rejects archived account', () async {
    final createAccount = CreateAccount(accounts);
    final a = await createAccount(
      name: 'BCA',
      accountType: AccountType.bank,
      initialBalance: 100000,
    );
    final b = await createAccount(
      name: 'Cash',
      accountType: AccountType.cash,
      initialBalance: 0,
    );
    await ArchiveAccount(accounts)(a.id);

    expect(
      () => CreateTransfer(transfers, accounts)(
        sourceAccountId: a.id,
        destinationAccountId: b.id,
        amount: 10000,
      ),
      throwsArgumentError,
    );
  });
}
