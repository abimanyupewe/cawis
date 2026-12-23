class Budget {
  const Budget({
    required this.id,
    required this.categoryId,
    this.name,
    required this.amount,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String categoryId;
  final String? name;
  final int amount;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Budget copyWith({
    String? categoryId,
    String? name,
    int? amount,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) => Budget(
    id: id,
    categoryId: categoryId ?? this.categoryId,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt ?? this.deletedAt,
  );
}
