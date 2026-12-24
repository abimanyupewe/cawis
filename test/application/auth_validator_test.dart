import 'package:cawis/application/services/auth_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('validates email', () {
    expect(AuthValidator.email('user@example.com'), isNull);
    expect(AuthValidator.email('  USER@example.com '), isNull);
    expect(AuthValidator.email(''), isNotNull);
    expect(AuthValidator.email('not-an-email'), isNotNull);
    expect(AuthValidator.email('${'a' * 310}@example.com'), isNotNull);
  });

  test('validates password length', () {
    expect(AuthValidator.password('password'), isNull);
    expect(AuthValidator.password('short'), isNotNull);
    expect(AuthValidator.password(''), isNotNull);
    expect(AuthValidator.password('a' * 129), isNotNull);
    expect(AuthValidator.password('a' * 128), isNull);
  });

  test('validates password confirmation', () {
    expect(AuthValidator.confirmPassword('password', ''), isNotNull);
    expect(AuthValidator.confirmPassword('password', 'password2'), isNotNull);
    expect(AuthValidator.confirmPassword('password', 'password'), isNull);
  });
}
