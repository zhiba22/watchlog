
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No connection to the server']);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException(
      [super.message = 'Not signed in or the session expired']);
}

final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found']);
}

final class RateLimitedException extends ApiException {
  const RateLimitedException(
      [super.message = 'Too many requests, try again in a moment']);
}

final class BadRequestException extends ApiException {
  const BadRequestException(this.status,
      [super.message = 'The server rejected the request']);

  final int status;
}

final class ServerException extends ApiException {
  const ServerException(this.status, [super.message = 'Server error']);

  final int status;
}

final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
