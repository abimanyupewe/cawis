class AppSetting {
  const AppSetting({required this.key, this.value, required this.updatedAt});

  final String key;
  final String? value;
  final DateTime updatedAt;
}
