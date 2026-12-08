import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart' show VoidCallback, kDebugMode;
import 'package:http/http.dart' as http;
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/storage/secure_store.dart';

/// The only place that talks HTTP (R5, R10).
///
/// One instance per host. Only an instance that is given a [SecureStore] sends
/// the `Authorization: Bearer` header, so a token is never sent to a host that
/// did not issue it (R9).
class ApiClient {
  ApiClient(
    http.Client client, {
    required this.host,
    this.basePath = '',
    SecureStore? store,
    this.timeout = defaultTimeout,
    VoidCallback? onUnauthorized,
  })  : _client = client,
        _store = store,
        _onUnauthorized = onUnauthorized;

  /// Creates a client with its own `http.Client`, so `main.dart` does not have
  /// to import `package:http`.
  ApiClient.standard({
    required String host,
    String basePath = '',
    SecureStore? store,
    VoidCallback? onUnauthorized,
  }) : this(
          http.Client(),
          host: host,
          basePath: basePath,
          store: store,
          onUnauthorized: onUnauthorized,
        );

  /// The timeout lives in this one place.
  static const Duration defaultTimeout = Duration(seconds: 10);

  final String host;
  final String basePath;
  final Duration timeout;

  final http.Client _client;
  final SecureStore? _store;
  final VoidCallback? _onUnauthorized;

  Future<Object?> get(String path, {Map<String, String>? query}) =>
      _send('GET', path, query: query);

  Future<Object?> post(String path, {Object? body}) =>
      _send('POST', path, body: body);

  Future<Object?> put(String path, {Object? body}) =>
      _send('PUT', path, body: body);

  Future<void> delete(String path) async {
    await _send('DELETE', path);
  }

  Future<Object?> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    final uri = Uri.https(host, '$basePath$path', query);
    final request = http.Request(method, uri)
      ..headers['Accept'] = 'application/json';

    final token = await _store?.readToken();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final stopwatch = Stopwatch()..start();
    final http.Response response;
    try {
      final streamed = await _client.send(request).timeout(timeout);
      response = await http.Response.fromStream(streamed).timeout(timeout);
    } on TimeoutException {
      throw _noConnection(method, uri, stopwatch, 'timeout');
    } on SocketException {
      throw _noConnection(method, uri, stopwatch, 'no connection');
    } on HandshakeException {
      throw _noConnection(method, uri, stopwatch, 'TLS failure');
    } on http.ClientException {
      throw _noConnection(method, uri, stopwatch, 'client error');
    }

    _log(method, uri, '${response.statusCode}', stopwatch);
    if (response.statusCode == 401 && token != null) _onUnauthorized?.call();
    _check(response);
    return _decode(response);
  }

  NoConnectionException _noConnection(
    String method,
    Uri uri,
    Stopwatch stopwatch,
    String reason,
  ) {
    _log(method, uri, reason, stopwatch);
    return NoConnectionException(
      reason == 'timeout'
          ? 'The server did not answer in time'
          : 'No connection to the server',
    );
  }

  void _check(http.Response response) {
    final status = response.statusCode;
    if (status >= 200 && status < 300) return;
    if (status == 401) throw const UnauthorizedException();
    if (status == 404) throw const NotFoundException();
    if (status == 429) throw const RateLimitedException();
    if (status >= 500) throw ServerException(status);
    if (status >= 400) throw BadRequestException(status);
    throw BadResponseException('Unexpected status $status');
  }

  Object? _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException catch (e) {
      throw BadResponseException('The answer is not valid JSON: ${e.message}');
    }
  }

  /// Debug only (R11): method, path, status and time. Never the token, never
  /// the body.
  void _log(String method, Uri uri, String outcome, Stopwatch stopwatch) {
    if (!kDebugMode) return;
    developer.log(
      '$method ${uri.path} -> $outcome (${stopwatch.elapsedMilliseconds} ms)',
      name: 'api',
    );
  }
}
