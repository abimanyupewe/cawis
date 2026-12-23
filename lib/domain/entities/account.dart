import '../enums/account_type.dart';

class Account {
  const Account({
    required this.id,
    required this.name,
    required this.accountType,
    this.provider,
    required this.initialBalance,
    this.isArchived = false,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String name;
  final AccountType accountType;
  final String? provider;
  final int initialBalance;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Account copyWith({
    String? name,
    AccountType? accountType,
    String? provider,
    int? initialBalance,
    bool? isArchived,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) => Account(
    id: id,
    name: name ?? this.name,
    accountType: accountType ?? this.accountType,
    provider: provider ?? this.provider,
    initialBalance: initialBalance ?? this.initialBalance,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt ?? this.deletedAt,
  );
}
