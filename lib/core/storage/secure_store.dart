
abstract interface class SecureStore {
  Future<String?> readToken();

  Future<bool> hasToken();

  Future<void> writeToken(String token);

  Future<void> deleteToken();
}
