import '../entities/app_setting.dart';

abstract interface class AppSettingsRepository {
  Future<String?> get(String key);
  Future<void> set(String key, String? value);
  Future<List<AppSetting>> getAll();
}
