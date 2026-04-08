/// Maps backend error codes to typed exceptions.
class ApiException implements Exception {
  const ApiException({
    required this.code,
    required this.message,
    this.statusCode,
  });

  final String code;
  final String message;
  final int? statusCode;

  bool get isUnauthorized =>
      statusCode == 401 ||
      code == 'AUTH_TOKEN_EXPIRED' ||
      code == 'AUTH_TOKEN_INVALID';

  bool get isNotFound => statusCode == 404;
  bool get isRateLimit => statusCode == 429;
  bool get isServerError => (statusCode ?? 0) >= 500;

  @override
  String toString() => 'ApiException($code): $message';
}

class NetworkException implements Exception {
  const NetworkException(this.message);
  final String message;

  @override
  String toString() => 'NetworkException: $message';
}
