/// Все ошибки работы с сервером. Класс sealed («запечатанный»):
/// все его подклассы обязаны лежать в этом же файле, поэтому компилятор
/// знает полный список и заставляет экраны обработать каждый вариант.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Нет интернета или сервер не ответил за 10 секунд.
final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No connection']);
}

/// 401: нужно войти заново.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

/// 404: такого ресурса нет.
final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Not found']);
}

/// Другие 4xx: сервер отклонил наш запрос.
final class BadRequestException extends ApiException {
  const BadRequestException([super.message = 'Bad request']);
}

/// 5xx: сервер сломался.
final class ServerException extends ApiException {
  const ServerException([super.message = 'Server error']);
}

/// Сервер ответил, но ответ не такой, как мы ждали (не JSON или не те поля).
final class BadResponseException extends ApiException {
  const BadResponseException([super.message = 'Bad response']);
}