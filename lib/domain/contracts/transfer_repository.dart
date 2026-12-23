import '../entities/transfer_group.dart';

abstract interface class TransferRepository {
  Future<List<TransferGroup>> getAll({
    String? accountId,
    DateTime? from,
    DateTime? to,
  });
  Future<TransferGroup?> getById(String id);
  Future<void> create(TransferGroup transfer);
  Future<void> softDelete(String id);
}
