import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/storage/memory_secure_store.dart';
import 'package:watchlog/features/account/data/fake_auth_repository.dart';
import 'package:watchlog/features/account/state/auth_notifier.dart';

void main() {
  late MemorySecureStore store;
  late FakeAuthRepository repository;

  setUp(() {
    store = MemorySecureStore();
    repository = FakeAuthRepository(store);
  });

  group('FakeAuthRepository', () {
    test('the right login stores a token, the wrong one does not', () async {
      await expectLater(
        repository.signIn(username: 'demo', password: 'bad'),
        throwsA(isA<UnauthorizedException>()),
      );
      expect(await store.hasToken(), isFalse);
      await repository.signIn(username: 'demo', password: 'demo1234');
      expect(await store.hasToken(), isTrue);
    });
  });

  group('AuthNotifier', () {
    test('restore without a token is signed out', () async {
      final notifier = AuthNotifier(repository);
      await notifier.restore();
      expect(notifier.status, AuthStatus.signedOut);
    });

    test('restore with a stored token is signed in', () async {
      await store.writeToken('t');
      final notifier = AuthNotifier(repository);
      await notifier.restore();
      expect(notifier.status, AuthStatus.signedIn);
    });

    test('a good login signs in', () async {
      final notifier = AuthNotifier(repository);
      await notifier.signIn(' demo ', 'demo1234');
      expect(notifier.status, AuthStatus.signedIn);
      expect(notifier.username, 'demo');
      expect(notifier.error, isNull);
    });

    test('a wrong password keeps the user out and records the error',
        () async {
      final notifier = AuthNotifier(repository);
      await notifier.restore();
      await notifier.signIn('demo', 'nope');
      expect(notifier.status, AuthStatus.signedOut);
      expect(notifier.error, isA<UnauthorizedException>());
      expect(notifier.busy, isFalse);
    });

    test('sign out deletes the token', () async {
      final notifier = AuthNotifier(repository);
      await notifier.signIn('demo', 'demo1234');
      await notifier.signOut();
      expect(notifier.status, AuthStatus.signedOut);
      expect(await store.hasToken(), isFalse);
    });

    test('a 401 signal signs out a signed-in user', () async {
      final signal = ValueNotifier<int>(0);
      final notifier = AuthNotifier(repository, sessionExpired: signal);
      await notifier.signIn('demo', 'demo1234');
      signal.value++;
      await Future<void>.delayed(Duration.zero);
      expect(notifier.status, AuthStatus.signedOut);
      expect(await store.hasToken(), isFalse);
    });

    test('a 401 signal does nothing when nobody is signed in', () async {
      final signal = ValueNotifier<int>(0);
      final notifier = AuthNotifier(repository, sessionExpired: signal);
      await notifier.restore();
      signal.value++;
      expect(notifier.status, AuthStatus.signedOut);
    });
  });
}
