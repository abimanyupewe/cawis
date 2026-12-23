/// Compile-time configuration passed via `--dart-define` /
/// `--dart-define-from-file`. Never put secrets here; values are extractable
/// from the built app bundle.
abstract final class AppConfig {
  static const appEnv = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );

  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:3000/api/v1',
  );

  static const enableSync = bool.fromEnvironment(
    'ENABLE_SYNC',
    defaultValue: false,
  );

  static bool get isProduction => appEnv == 'production';
}
