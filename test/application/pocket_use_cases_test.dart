import 'package:cawis/application/use_cases/pocket_use_cases.dart';
import 'package:cawis/domain/enums/pocket_status.dart';
import 'package:cawis/infrastructure/database/app_database.dart';
import 'package:cawis/infrastructure/repositories/pocket_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late DriftPocketRepository repo;

  setUp(() {
    db = AppDatabase.memory();
    repo = DriftPocketRepository(db);
  });

  tearDown(() => db.close());

  test('create, update, archive pocket and reject empty name', () async {
    final create = CreatePocket(repo);
    final pocket = await create(name: '  Emergency  ', description: 'Fund');
    expect(pocket.name, 'Emergency');
    expect(pocket.description, 'Fund');

    expect(() => create(name: '   '), throwsArgumentError);

    final updated = await UpdatePocket(repo)(
      pocket,
      name: 'Emergency Fund',
      description: '',
    );
    expect(updated.name, 'Emergency Fund');
    expect(updated.description, isNull);

    await ArchivePocket(repo)(pocket.id);
    expect(await repo.getAll(), isEmpty);
    final archived = await repo.getAll(includeArchived: true);
    expect(archived.single.status, PocketStatus.archived);
    expect(
      () => repo.allocate(id: 'x', pocketId: pocket.id, amount: 1000),
      throwsArgumentError,
    );
  });

  test('allocate, withdraw, and move funds validate balances', () async {
    final a = await CreatePocket(repo)(name: 'A');
    final b = await CreatePocket(repo)(name: 'B');
    final allocate = AllocateToPocket(repo);
    final withdraw = WithdrawFromPocket(repo);
    final move = MoveBetweenPockets(repo);

    await allocate(pocketId: a.id, amount: 100000);
    expect(await repo.getBalance(a.id), 100000);

    expect(() => allocate(pocketId: a.id, amount: 0), throwsArgumentError);

    await withdraw(pocketId: a.id, amount: 40000);
    expect(await repo.getBalance(a.id), 60000);
    expect(() => withdraw(pocketId: a.id, amount: 60001), throwsArgumentError);

    await move(sourcePocketId: a.id, destinationPocketId: b.id, amount: 25000);
    expect(await repo.getBalance(a.id), 35000);
    expect(await repo.getBalance(b.id), 25000);

    final history = await repo.getHistory(a.id);
    expect(history.where((e) => e.type.name == 'moveOut'), hasLength(1));
    expect(
      history.where((e) => e.type.name == 'moveOut').single.referenceId,
      isNotNull,
    );

    expect(
      () => move(sourcePocketId: a.id, destinationPocketId: a.id, amount: 1),
      throwsArgumentError,
    );
    expect(
      () =>
          move(sourcePocketId: a.id, destinationPocketId: b.id, amount: 999999),
      throwsArgumentError,
    );
  });
}
