abstract interface class AuthRepository {
  /// Возвращает токен или бросает ApiException.
  Future<String> login(String email, String password);
}