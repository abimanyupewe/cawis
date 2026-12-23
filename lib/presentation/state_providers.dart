import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/di/providers.dart';
import '../domain/entities/account.dart';
import '../domain/entities/category.dart';
import '../domain/entities/transaction.dart';
import '../domain/entities/transfer_group.dart';

final accountsProvider = FutureProvider<List<Account>>(
  (ref) => ref.watch(accountRepositoryProvider).getAll(includeArchived: true),
);

final accountBalancesProvider = FutureProvider<Map<String, int>>(
  (ref) => ref.watch(accountRepositoryProvider).getAllBalances(),
);

final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(categoryRepositoryProvider).getAll(),
);

final transactionsProvider = FutureProvider<List<Transaction>>(
  (ref) => ref.watch(transactionRepositoryProvider).getAll(),
);

final transfersProvider = FutureProvider<List<TransferGroup>>(
  (ref) => ref.watch(transferRepositoryProvider).getAll(),
);

void invalidateFinanceData(WidgetRef ref) {
  ref.invalidate(accountsProvider);
  ref.invalidate(accountBalancesProvider);
  ref.invalidate(categoriesProvider);
  ref.invalidate(transactionsProvider);
  ref.invalidate(transfersProvider);
}
