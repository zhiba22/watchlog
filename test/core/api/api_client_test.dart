import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:watchlog/core/api/api_client.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/storage/memory_secure_store.dart';

import '../../support/fixtures.dart';

ApiClient clientFor(
  MockClient mock, {
  MemorySecureStore? store,
  Duration? timeout,
  void Function()? onUnauthorized,
}) {
  return ApiClient(
    mock,
    host: 'example.test',
    basePath: '/api',
    store: store,
    timeout: timeout ?? ApiClient.defaultTimeout,
    onUnauthorized: onUnauthorized,
  );
}

void main() {
  group('ApiClient requests', () {
    test('decodes a JSON body', () async {
      final api = clientFor(MockClient((_) async => jsonResponse([
            {'a': 1},
          ])));
      expect(await api.get('/things'), [
        {'a': 1},
      ]);
    });

    test('builds an https Uri from host, base path and query', () async {
      Uri? seen;
      final api = clientFor(MockClient((request) async {
        seen = request.url;
        return jsonResponse([]);
      }));
      await api.get('/things', query: {'page': '2'});
      expect(seen?.scheme, 'https');
      expect(seen?.host, 'example.test');
      expect(seen?.path, '/api/things');
      expect(seen?.queryParameters, {'page': '2'});
    });

    test('adds the Authorization header from the secure store', () async {
      String? header;
      final api = clientFor(
        MockClient((request) async {
          header = request.headers['Authorization'];
          return jsonResponse([]);
        }),
        store: MemorySecureStore('secret'),
      );
      await api.get('/things');
      expect(header, 'Bearer secret');
    });

    test('sends no Authorization header without a store', () async {
      String? header = 'unset';
      final api = clientFor(MockClient((request) async {
        header = request.headers['Authorization'];
        return jsonResponse([]);
      }));
      await api.get('/things');
      expect(header, isNull);
    });

    test('POST sends a JSON body with a JSON Content-Type', () async {
      http.Request? seen;
      final api = clientFor(MockClient((request) async {
        seen = request;
        return jsonResponse({'id': 1}, 201);
      }));
      final result = await api.post('/things', body: {'name': 'x'});
      expect(seen?.method, 'POST');
      expect(seen?.headers['Content-Type'], contains('application/json'));
      expect(jsonDecode(seen?.body ?? ''), {'name': 'x'});
      expect(result, {'id': 1});
    });

    test('an empty body (204) decodes to null', () async {
      final api = clientFor(MockClient((_) async => http.Response('', 204)));
      expect(await api.get('/things/1'), isNull);
    });
  });

  group('ApiClient errors', () {
    final statusCases = <int, Matcher>{
      401: isA<UnauthorizedException>(),
      404: isA<NotFoundException>(),
      429: isA<RateLimitedException>(),
      400: isA<BadRequestException>(),
      500: isA<ServerException>(),
      503: isA<ServerException>(),
    };

    for (final entry in statusCases.entries) {
      test('status ${entry.key} is mapped to its exception', () async {
        final api = clientFor(
          MockClient((_) async => http.Response('', entry.key)),
        );
        await expectLater(api.get('/things'), throwsA(entry.value));
      });
    }

    test('ServerException keeps the status', () async {
      final api = clientFor(MockClient((_) async => http.Response('', 503)));
      await expectLater(
        api.get('/things'),
        throwsA(isA<ServerException>().having((e) => e.status, 'status', 503)),
      );
    });

    test('SocketException becomes NoConnectionException', () async {
      final api = clientFor(
        MockClient((_) async => throw const SocketException('offline')),
      );
      await expectLater(
        api.get('/things'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('a request that never answers times out as NoConnectionException',
        () async {
      final never = Completer<http.Response>();
      final api = clientFor(
        MockClient((_) => never.future),
        timeout: const Duration(milliseconds: 50),
      );
      await expectLater(
        api.get('/things'),
        throwsA(isA<NoConnectionException>()),
      );
    });

    test('invalid JSON becomes BadResponseException', () async {
      final api =
          clientFor(MockClient((_) async => http.Response('nope', 200)));
      await expectLater(
        api.get('/things'),
        throwsA(isA<BadResponseException>()),
      );
    });
  });

  group('ApiClient 401 hook', () {
    test('a 401 on a request with a token calls onUnauthorized', () async {
      var calls = 0;
      final api = clientFor(
        MockClient((_) async => http.Response('', 401)),
        store: MemorySecureStore('expired'),
        onUnauthorized: () {
          calls++;
        },
      );
      await expectLater(
        api.get('/things'),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(calls, 1);
    });

    test('a 401 without a token does not call onUnauthorized', () async {
      var calls = 0;
      final api = clientFor(
        MockClient((_) async => http.Response('', 401)),
        onUnauthorized: () {
          calls++;
        },
      );
      await expectLater(
        api.get('/things'),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(calls, 0);
    });
  });
}
