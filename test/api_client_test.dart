import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/api/api_exception.dart';

ApiClient _clientWith(Future<http.Response> Function(http.Request) handler) {
  return ApiClient(host: 'x.test', client: MockClient(handler));
}

void main() {
  test('200: returns decoded json', () async {
    final api = _clientWith((_) async => http.Response('{"a":1}', 200));
    final json = await api.getJson('/a');
    expect(json, {'a': 1});
  });

  test('401: calls onUnauthorized and throws UnauthorizedException', () async {
    var called = false;
    final api = ApiClient(
      host: 'x.test',
      client: MockClient((_) async => http.Response('', 401)),
      onUnauthorized: () => called = true,
    );
    await expectLater(api.getJson('/a'), throwsA(isA<UnauthorizedException>()));
    expect(called, isTrue);
  });

  test('404: NotFoundException', () async {
    final api = _clientWith((_) async => http.Response('', 404));
    await expectLater(api.getJson('/a'), throwsA(isA<NotFoundException>()));
  });

  test('500: ServerException', () async {
    final api = _clientWith((_) async => http.Response('', 500));
    await expectLater(api.getJson('/a'), throwsA(isA<ServerException>()));
  });

  test('SocketException: NoConnectionException', () async {
    final api = _clientWith((_) async => throw const SocketException('down'));
    await expectLater(
      api.getJson('/a'),
      throwsA(isA<NoConnectionException>()),
    );
  });

  testWidgets('timeout after 10 s: NoConnectionException', (tester) async {
    final never = Completer<http.Response>();
    final api = _clientWith((_) => never.future);
    final result = expectLater(
      api.getJson('/a'),
      throwsA(isA<NoConnectionException>()),
    );
    await tester.pump(const Duration(seconds: 11));
    await result;
  });
}