import '../enums/pocket_status.dart';

class Pocket {
  const Pocket({
    required this.id,
    required this.name,
    this.description,
    this.status = PocketStatus.active,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String name;
  final String? description;
  final PocketStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  Pocket copyWith({
    String? name,
    String? description,
    PocketStatus? status,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) => Pocket(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    status: status ?? this.status,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt ?? this.deletedAt,
  );
}
