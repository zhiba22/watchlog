import 'package:watchlog/core/storage/secure_store.dart';

/// [SecureStore] that keeps the token in memory. Used by the fakes
/// (`USE_FAKES=true`) and by tests.
class MemorySecureStore implements SecureStore {
  MemorySecureStore([String? token]) : _token = token;

  String? _token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<bool> hasToken() async => _token != null;

  @override
  Future<void> writeToken(String token) async => _token = token;

  @override
  Future<void> deleteToken() async => _token = null;
}
