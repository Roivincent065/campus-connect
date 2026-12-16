sealed class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection or server unreachable.',
  ]);
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Your session has expired. Please log in again.',
  ]) : super(statusCode: 401);
}

class NotFoundException extends AppException {
  const NotFoundException([
    super.message = 'The requested record was not found.',
  ]) : super(statusCode: 404);
}

class ValidationException extends AppException {
  final Map<String, String> fieldErrors;

  const ValidationException(
    super.message, {
    this.fieldErrors = const {},
  }) : super(statusCode: 422);
}

class ServerException extends AppException {
  const ServerException([
    super.message = 'An unexpected server error occurred.',
    int? statusCode,
  ]) : super(statusCode: statusCode);
}
