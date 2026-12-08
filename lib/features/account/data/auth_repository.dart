/// Signing in and out. The repository never returns the token: it goes to the
/// secure store, and `ApiClient` reads it from there (R9, R29).
abstract interface class AuthRepository {
  /// Returns the signed-in user name.
  Future<String> signIn({required String username, required String password});

  Future<void> signOut();

  /// True when a token is stored, so the app can open signed in after a restart.
  Future<bool> hasSession();
}
