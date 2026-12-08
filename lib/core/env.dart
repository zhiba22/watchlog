/// The only file that reads `--dart-define` values (R41).
abstract final class Env {
  /// `dev` by default, `prod` from env/prod.json.
  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// `--dart-define=USE_FAKES=true` runs the whole app without a network.
  static const bool useFakes = bool.fromEnvironment('USE_FAKES');

  static const String tvmazeHost = String.fromEnvironment(
    'TVMAZE_HOST',
    defaultValue: 'api.tvmaze.com',
  );

  static const String mockHost = String.fromEnvironment(
    'MOCK_HOST',
    defaultValue: 'YOUR-PROJECT-ID.mockapi.io',
  );

  static const String mockBasePath = String.fromEnvironment(
    'MOCK_BASE_PATH',
    defaultValue: '/api/v1',
  );

  static const String authHost = String.fromEnvironment(
    'AUTH_HOST',
    defaultValue: 'dummyjson.com',
  );
}
