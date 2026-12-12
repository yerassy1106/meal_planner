class Env {
  const Env._();

  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const fakeOffline = bool.fromEnvironment('FAKE_OFFLINE');
  static const name = String.fromEnvironment(
    'ENV_NAME',
    defaultValue: 'dev',
  );
  static const mealDbHost = String.fromEnvironment(
    'MEALDB_HOST',
    defaultValue: 'www.themealdb.com',
  );
  static const mockApiHost = String.fromEnvironment(
    'MOCKAPI_HOST',
    defaultValue: '6b18ff19024dcaf4a4c1b105.mockapi.io',
  );
  static const appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.0',
  );
}