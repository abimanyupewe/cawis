class SecuritySettings {
  const SecuritySettings({
    required this.onboardingCompleted,
    required this.pinEnabled,
    required this.biometricEnabled,
  });

  final bool onboardingCompleted;
  final bool pinEnabled;
  final bool biometricEnabled;
}
