abstract final class AuthValidator {
  static final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? email(String value) {
    final email = value.trim();
    if (email.isEmpty) return 'Email is required.';
    if (email.length > 320) return 'Email must be at most 320 characters.';
    if (!_emailPattern.hasMatch(email)) return 'Enter a valid email address.';
    return null;
  }

  static String? password(String value) {
    if (value.isEmpty) return 'Password is required.';
    if (value.length < 8) return 'Password must be at least 8 characters.';
    if (value.length > 128) return 'Password must be at most 128 characters.';
    return null;
  }

  static String? confirmPassword(String password, String confirmation) {
    if (confirmation.isEmpty) return 'Please confirm your password.';
    if (password != confirmation) return 'Passwords do not match.';
    return null;
  }
}
