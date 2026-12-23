import '../enums/transaction_source.dart';
import '../enums/transaction_type.dart';

class Transaction {
  const Transaction({
    required this.id,
    required this.accountId,
    this.categoryId,
    required this.type,
    required this.amount,
    this.description,
    required this.transactionDate,
    required this.source,
    this.externalReference,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String accountId;
  final String? categoryId;
  final TransactionType type;
  final int amount;
  final String? description;
  final DateTime transactionDate;
  final TransactionSource source;
  final String? externalReference;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Transaction copyWith({
    String? accountId,
    String? categoryId,
    TransactionType? type,
    int? amount,
    String? description,
    DateTime? transactionDate,
    TransactionSource? source,
    String? externalReference,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) => Transaction(
    id: id,
    accountId: accountId ?? this.accountId,
    categoryId: categoryId ?? this.categoryId,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    description: description ?? this.description,
    transactionDate: transactionDate ?? this.transactionDate,
    source: source ?? this.source,
    externalReference: externalReference ?? this.externalReference,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt ?? this.deletedAt,
  );
}
