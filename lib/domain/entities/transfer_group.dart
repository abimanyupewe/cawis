class TransferGroup {
  const TransferGroup({
    required this.id,
    required this.sourceAccountId,
    required this.destinationAccountId,
    required this.amount,
    required this.transferDate,
    this.note,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String sourceAccountId;
  final String destinationAccountId;
  final int amount;
  final DateTime transferDate;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  TransferGroup copyWith({DateTime? updatedAt, DateTime? deletedAt}) =>
      TransferGroup(
        id: id,
        sourceAccountId: sourceAccountId,
        destinationAccountId: destinationAccountId,
        amount: amount,
        transferDate: transferDate,
        note: note,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        deletedAt: deletedAt ?? this.deletedAt,
      );
}
