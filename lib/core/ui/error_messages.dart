import 'package:meal_planner/core/api/api_exception.dart';

String messageFor(ApiException error) {
  return switch (error) {
    NoConnectionException() => 'No internet connection. Check your network.',
    UnauthorizedException() => 'Please sign in again.',
    NotFoundException() => 'We could not find what you asked for.',
    BadRequestException() => 'The server rejected the request.',
    ServerException() => 'The server has a problem. Try again later.',
    BadResponseException() => 'The server sent something unexpected.',
  };
}