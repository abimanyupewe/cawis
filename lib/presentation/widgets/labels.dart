import '../../domain/enums/account_type.dart';
import '../../domain/enums/category_type.dart';

extension AccountTypeLabel on AccountType {
  String get label => switch (this) {
    AccountType.bank => 'Bank',
    AccountType.eWallet => 'E-Wallet',
    AccountType.cash => 'Cash',
    AccountType.other => 'Other',
  };
}

extension CategoryTypeLabel on CategoryType {
  String get label => switch (this) {
    CategoryType.income => 'Income',
    CategoryType.expense => 'Expense',
  };
}
