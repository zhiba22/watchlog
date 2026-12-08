/// Everything that can go wrong on the wire, as one sealed family (R6).
/// A `switch` over it has no `default`, so adding a subclass breaks the build
/// until every screen handles it.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No network, DNS failure, TLS failure or a timeout.
final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No connection to the server']);
}

/// 401: not signed in, or the token expired.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException(
      [super.message = 'Not signed in or the session expired']);
}

/// 404: the thing is gone.
final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found']);
}

/// 429: too many requests (TVMaze allows about 20 per 10 seconds).
final class RateLimitedException extends ApiException {
  const RateLimitedException(
      [super.message = 'Too many requests, try again in a moment']);
}

/// Any other 4xx: the server refused the request.
final class BadRequestException extends ApiException {
  const BadRequestException(this.status,
      [super.message = 'The server rejected the request']);

  final int status;
}

/// 5xx: the server failed.
final class ServerException extends ApiException {
  const ServerException(this.status, [super.message = 'Server error']);

  final int status;
}

/// The answer arrived but is not what the app expects (broken JSON, a field
/// of the wrong type). The message names the resource and the field.
final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
