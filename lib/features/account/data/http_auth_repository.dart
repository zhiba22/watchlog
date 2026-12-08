import 'package:watchlog/core/api/api_client.dart';
import 'package:watchlog/core/api/api_exception.dart';
import 'package:watchlog/core/api/json.dart';
import 'package:watchlog/core/storage/secure_store.dart';
import 'package:watchlog/features/account/data/auth_repository.dart';

/// [AuthRepository] over `POST /auth/login` of dummyjson.com (a real JWT).
///
/// Use an [ApiClient] without a store here: a login request carries no token.
/// The token is written to the [SecureStore] once and never returned.
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._store);

  final ApiClient _api;
  final SecureStore _store;

  @override
  Future<String> signIn({
    required String username,
    required String password,
  }) async {
    final Object? raw;
    try {
      raw = await _api.post(
        '/auth/login',
        body: {'username': username, 'password': password},
      );
    } on BadRequestException catch (e) {
      // dummyjson answers 400 for wrong credentials.
      if (e.status == 400) {
        throw const UnauthorizedException('Wrong username or password');
      }
      rethrow;
    }
    try {
      final json = Json.asMap(raw, 'login response');
      final token = Json.stringOrNull(json, 'accessToken') ??
          Json.stringOrNull(json, 'token');
      if (token == null) {
        throw const FormatException('field "accessToken": missing');
      }
      await _store.writeToken(token);
      return Json.stringOrNull(json, 'username') ?? username;
    } on FormatException catch (e) {
      throw BadResponseException('auth: ${e.message}');
    }
  }

  @override
  Future<void> signOut() => _store.deleteToken();

  @override
  Future<bool> hasSession() => _store.hasToken();
}
