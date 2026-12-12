import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/core/storage/memory_cache_store.dart';
import 'package:meal_planner/features/recipes/http_recipe_repository.dart';

HttpRecipeRepository _build(http.Client client) {
  return HttpRecipeRepository(
    ApiClient(host: 'test.local', client: client),
    MemoryCacheStore(),
  );
}

void main() {
  test('offline after a good load returns the saved list with its time',
      () async {
    var offline = false;
    final client = MockClient((request) async {
      if (offline) throw const SocketException('no network');
      final body = jsonEncode({
        'meals': [
          {'idMeal': '1', 'strMeal': 'Soup'},
        ],
      });
      return http.Response(body, 200);
    });
    final repo = _build(client);

    final online = await repo.search('');
    expect(online.isStale, isFalse);

    offline = true;
    final cached = await repo.search('');
    expect(cached.isStale, isTrue);
    expect(cached.items.single.name, 'Soup');
  });

  test('offline with no saved list throws NoConnectionException', () async {
    final client = MockClient(
      (request) async => throw const SocketException('no network'),
    );
    final repo = _build(client);

    expect(repo.search(''), throwsA(isA<NoConnectionException>()));
  });
}