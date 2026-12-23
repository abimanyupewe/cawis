import 'package:drift/drift.dart';

import '../../domain/contracts/app_settings_repository.dart';
import '../../domain/entities/app_setting.dart';
import '../database/app_database.dart';
import 'mappers.dart';

class DriftAppSettingsRepository implements AppSettingsRepository {
  DriftAppSettingsRepository(this._db);

  final AppDatabase _db;

  @override
  Future<String?> get(String key) async {
    final row = await (_db.select(
      _db.appSettingsTable,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  @override
  Future<void> set(String key, String? value) async {
    await _db
        .into(_db.appSettingsTable)
        .insertOnConflictUpdate(
          AppSettingsTableCompanion(
            key: Value(key),
            value: Value(value),
            updatedAt: Value(DateTime.now().toUtc()),
          ),
        );
  }

  @override
  Future<List<AppSetting>> getAll() async {
    final rows = await _db.select(_db.appSettingsTable).get();
    return rows.map(appSettingFromRow).toList();
  }
}
