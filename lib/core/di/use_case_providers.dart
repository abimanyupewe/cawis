import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/use_cases/account_use_cases.dart';
import '../../application/use_cases/category_use_cases.dart';
import '../../application/use_cases/transaction_use_cases.dart';
import '../../application/use_cases/transfer_use_cases.dart';
import 'providers.dart';

final createAccountProvider = Provider<CreateAccount>(
  (ref) => CreateAccount(ref.watch(accountRepositoryProvider)),
);
final updateAccountProvider = Provider<UpdateAccount>(
  (ref) => UpdateAccount(ref.watch(accountRepositoryProvider)),
);
final archiveAccountProvider = Provider<ArchiveAccount>(
  (ref) => ArchiveAccount(ref.watch(accountRepositoryProvider)),
);

final createCategoryProvider = Provider<CreateCategory>(
  (ref) => CreateCategory(ref.watch(categoryRepositoryProvider)),
);
final updateCategoryProvider = Provider<UpdateCategory>(
  (ref) => UpdateCategory(ref.watch(categoryRepositoryProvider)),
);
final deleteCategoryProvider = Provider<DeleteCategory>(
  (ref) => DeleteCategory(
    ref.watch(categoryRepositoryProvider),
    ref.watch(transactionRepositoryProvider),
  ),
);

final createTransactionProvider = Provider<CreateTransaction>(
  (ref) => CreateTransaction(
    ref.watch(transactionRepositoryProvider),
    ref.watch(accountRepositoryProvider),
    ref.watch(categoryRepositoryProvider),
  ),
);
final updateTransactionProvider = Provider<UpdateTransaction>(
  (ref) => UpdateTransaction(
    ref.watch(transactionRepositoryProvider),
    ref.watch(accountRepositoryProvider),
    ref.watch(categoryRepositoryProvider),
  ),
);
final deleteTransactionProvider = Provider<DeleteTransaction>(
  (ref) => DeleteTransaction(ref.watch(transactionRepositoryProvider)),
);

final createTransferProvider = Provider<CreateTransfer>(
  (ref) => CreateTransfer(
    ref.watch(transferRepositoryProvider),
    ref.watch(accountRepositoryProvider),
  ),
);
final updateTransferProvider = Provider<UpdateTransfer>(
  (ref) => UpdateTransfer(
    ref.watch(transferRepositoryProvider),
    ref.watch(accountRepositoryProvider),
  ),
);
final deleteTransferProvider = Provider<DeleteTransfer>(
  (ref) => DeleteTransfer(ref.watch(transferRepositoryProvider)),
);
