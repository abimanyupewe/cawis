import '../enums/pocket_transaction_type.dart';

class PocketTransaction {
  const PocketTransaction({
    required this.id,
    required this.pocketId,
    required this.type,
    required this.amount,
    this.referenceId,
    required this.createdAt,
  });

  final String id;
  final String pocketId;
  final PocketTransactionType type;
  final int amount;
  final String? referenceId;
  final DateTime createdAt;
}
