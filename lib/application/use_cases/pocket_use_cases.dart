import '../../domain/contracts/pocket_repository.dart';
import '../../domain/contracts/financial_core.dart';
import '../../domain/entities/pocket.dart';
import '../../domain/enums/pocket_status.dart';
import 'account_use_cases.dart';

class CreatePocket {
  CreatePocket(
    this._repository, {
    IdGenerator? idGenerator,
    FinancialCore? core,
  }) : _id = idGenerator ?? defaultIdGenerator,
       _core = core ?? const DartFinancialCore();

  final PocketRepository _repository;
  final IdGenerator _id;
  final FinancialCore _core;

  Future<Pocket> call({required String name, String? description}) async {
    final trimmed = _core.normalizeRequiredText(name);
    final now = DateTime.now().toUtc();
    final pocket = Pocket(
      id: _id(),
      name: trimmed,
      description: _core.normalizeOptionalText(description),
      createdAt: now,
      updatedAt: now,
    );
    await _repository.upsert(pocket);
    return pocket;
  }
}

class UpdatePocket {
  UpdatePocket(this._repository, {FinancialCore? core})
    : _core = core ?? const DartFinancialCore();

  final PocketRepository _repository;
  final FinancialCore _core;

  Future<Pocket> call(
    Pocket pocket, {
    required String name,
    String? description,
  }) async {
    final trimmed = _core.normalizeRequiredText(name);
    final updated = Pocket(
      id: pocket.id,
      name: trimmed,
      description: _core.normalizeOptionalText(description),
      status: pocket.status,
      createdAt: pocket.createdAt,
      updatedAt: DateTime.now().toUtc(),
      deletedAt: pocket.deletedAt,
    );
    await _repository.upsert(updated);
    return updated;
  }
}

class ArchivePocket {
  ArchivePocket(this._repository);

  final PocketRepository _repository;

  Future<void> call(String id) async {
    final pocket = await _repository.getById(id);
    if (pocket == null) {
      throw ArgumentError.value(id, 'id', 'pocket not found');
    }
    await _repository.upsert(
      pocket.copyWith(
        status: PocketStatus.archived,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
  }
}

class AllocateToPocket {
  AllocateToPocket(this._repository, {IdGenerator? idGenerator})
    : _id = idGenerator ?? defaultIdGenerator;

  final PocketRepository _repository;
  final IdGenerator _id;

  Future<void> call({required String pocketId, required int amount}) =>
      _repository.allocate(id: _id(), pocketId: pocketId, amount: amount);
}

class WithdrawFromPocket {
  WithdrawFromPocket(this._repository, {IdGenerator? idGenerator})
    : _id = idGenerator ?? defaultIdGenerator;

  final PocketRepository _repository;
  final IdGenerator _id;

  Future<void> call({required String pocketId, required int amount}) =>
      _repository.withdraw(id: _id(), pocketId: pocketId, amount: amount);
}

class MoveBetweenPockets {
  MoveBetweenPockets(this._repository, {IdGenerator? idGenerator})
    : _id = idGenerator ?? defaultIdGenerator;

  final PocketRepository _repository;
  final IdGenerator _id;

  Future<void> call({
    required String sourcePocketId,
    required String destinationPocketId,
    required int amount,
  }) => _repository.move(
    outId: _id(),
    inId: _id(),
    sourcePocketId: sourcePocketId,
    destinationPocketId: destinationPocketId,
    amount: amount,
  );
}
