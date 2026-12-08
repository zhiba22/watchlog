import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:watchlog/core/api/api_client.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/storage/memory_secure_store.dart';
import 'package:watchlog/features/account/data/fake_auth_repository.dart';
import 'package:watchlog/features/account/data/http_auth_repository.dart';

import '../../../support/fixtures.dart';

HttpAuthRepository build(MockClient mock, MemorySecureStore store) {
  return HttpAuthRepository(ApiClient(mock, host: 'auth.test'), store);
}

void main() {
  group('HttpAuthRepository', () {
    test('a successful sign-in stores the token and returns the user name',
        () async {
      final store = MemorySecureStore();
      http.Request? seen;
      final repo = build(
        MockClient((request) async {
          seen = request;
          return jsonResponse({'accessToken': 'abc', 'username': 'emilys'});
        }),
        store,
      );
      final user = await repo.signIn(username: 'emilys', password: 'pw');
      expect(user, 'emilys');
      expect(await store.readToken(), 'abc');
      expect(await repo.hasSession(), isTrue);
      expect(seen?.url.path, '/auth/login');
      expect(seen?.headers['Authorization'], isNull);
      expect(jsonDecode(seen?.body ?? ''), {
        'username': 'emilys',
        'password': 'pw',
      });
    });

    test('an older response with "token" is accepted', () async {
      final store = MemorySecureStore();
      final repo = build(
        MockClient((_) async => jsonResponse({'token': 'old-style'})),
        store,
      );
      await repo.signIn(username: 'u', password: 'p');
      expect(await store.readToken(), 'old-style');
    });

    test(
        'wrong credentials (400) become UnauthorizedException and store '
        'nothing', () async {
      final store = MemorySecureStore();
      final repo = build(
        MockClient((_) async => jsonResponse({'message': 'Invalid'}, 400)),
        store,
      );
      await expectLater(
        repo.signIn(username: 'u', password: 'bad'),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(await repo.hasSession(), isFalse);
    });

    test('an answer without a token is BadResponseException', () async {
      final store = MemorySecureStore();
      final repo = build(
        MockClient((_) async => jsonResponse({'username': 'u'})),
        store,
      );
      await expectLater(
        repo.signIn(username: 'u', password: 'p'),
        throwsA(isA<BadResponseException>()),
      );
      expect(await repo.hasSession(), isFalse);
    });

    test('signOut deletes the token', () async {
      final store = MemorySecureStore('abc');
      final repo = build(MockClient((_) async => jsonResponse({})), store);
      await repo.signOut();
      expect(await repo.hasSession(), isFalse);
    });
  });

  group('FakeAuthRepository', () {
    test('accepts the demo login and stores a token', () async {
      final store = MemorySecureStore();
      final repo = FakeAuthRepository(store);
      await repo.signIn(
        username: FakeAuthRepository.validUsername,
        password: FakeAuthRepository.validPassword,
      );
      expect(await repo.hasSession(), isTrue);
    });

    test('rejects any other login', () async {
      final repo = FakeAuthRepository(MemorySecureStore());
      await expectLater(
        repo.signIn(username: 'demo', password: 'wrong'),
        throwsA(isA<UnauthorizedException>()),
      );
    });

    test('can fail on demand', () async {
      final repo = FakeAuthRepository(MemorySecureStore())
        ..failure = const NoConnectionException();
      await expectLater(
        repo.signIn(username: 'demo', password: 'demo1234'),
        throwsA(isA<NoConnectionException>()),
      );
    });
  });
}
