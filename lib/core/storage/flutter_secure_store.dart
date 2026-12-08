import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:watchlog/core/storage/secure_store.dart';

/// [SecureStore] backed by the platform keystore (Android Keystore / iOS Keychain).
class FlutterSecureStore implements SecureStore {
  FlutterSecureStore([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  static const String _key = 'auth_token';

  final FlutterSecureStorage _storage;

  @override
  Future<String?> readToken() => _storage.read(key: _key);

  @override
  Future<bool> hasToken() async => (await _storage.read(key: _key)) != null;

  @override
  Future<void> writeToken(String token) =>
      _storage.write(key: _key, value: token);

  @override
  Future<void> deleteToken() => _storage.delete(key: _key);
}
