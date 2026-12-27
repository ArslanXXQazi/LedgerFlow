class AppException implements Exception {
  const AppException(
    this.message, {
    this.statusCode = 500,
    this.code,
  });

  final String message;
  final int statusCode;
  final String? code;

  factory AppException.network() => const AppException(
        'Network error simulated. Please check your connection and retry.',
        statusCode: 503,
        code: 'SIMULATED_NETWORK_ERROR',
      );

  factory AppException.unauthorized([String message = 'Invalid credentials.']) =>
      AppException(message, statusCode: 401, code: 'UNAUTHORIZED');

  factory AppException.forbidden([
    String message = '403 Forbidden: Only the shop owner can perform this action.',
  ]) =>
      AppException(message, statusCode: 403, code: 'FORBIDDEN');

  factory AppException.notFound([String message = 'Record not found.']) =>
      AppException(message, statusCode: 404, code: 'NOT_FOUND');

  factory AppException.conflict(String message) =>
      AppException(message, statusCode: 409, code: 'CONFLICT');

  factory AppException.badRequest(String message) =>
      AppException(message, statusCode: 400, code: 'BAD_REQUEST');

  @override
  String toString() => message;
}
