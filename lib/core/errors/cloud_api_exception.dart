class CloudApiException implements Exception {
  const CloudApiException(this.message, {required this.statusCode, this.code});

  final String message;
  final int statusCode;
  final String? code;

  @override
  String toString() => message;
}
