
abstract interface class AuthRepository {
  Future<String> signIn({required String username, required String password});

  Future<void> signOut();

  Future<bool> hasSession();
}
