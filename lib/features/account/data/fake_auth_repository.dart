import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/storage/secure_store.dart';
import 'package:watchlog/features/account/data/auth_repository.dart';

/// [AuthRepository] for `USE_FAKES=true` and for tests.
/// The only valid login is `demo` / `demo1234`. Set [failure] to make
/// `signIn` throw it.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._store);

  static const String validUsername = 'demo';
  static const String validPassword = 'demo1234';

  final SecureStore _store;

  ApiException? failure;

  @override
  Future<String> signIn({
    required String username,
    required String password,
  }) async {
    final error = failure;
    if (error != null) throw error;
    if (username != validUsername || password != validPassword) {
      throw const UnauthorizedException('Wrong username or password');
    }
    await _store.writeToken('fake-token');
    return username;
  }

  @override
  Future<void> signOut() => _store.deleteToken();

  @override
  Future<bool> hasSession() => _store.hasToken();
}
