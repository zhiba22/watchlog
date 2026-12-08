/// Where the auth token lives (R29). Only `ApiClient` reads the token value;
/// a repository may write it at sign-in, check that it exists, or delete it.
abstract interface class SecureStore {
  Future<String?> readToken();

  Future<bool> hasToken();

  Future<void> writeToken(String token);

  Future<void> deleteToken();
}
