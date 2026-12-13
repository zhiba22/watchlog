abstract final class Env {
  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// `--dart-define=USE_FAKES=true` 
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
