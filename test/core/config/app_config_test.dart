import 'package:cawis/core/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults target local development without sync', () {
    expect(AppConfig.appEnv, 'development');
    expect(AppConfig.apiBaseUrl, 'http://localhost:3000/api/v1');
    expect(AppConfig.enableSync, isFalse);
    expect(AppConfig.isProduction, isFalse);
  });
}
