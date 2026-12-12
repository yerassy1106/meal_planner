import 'dart:convert';
import 'dart:developer';

import 'package:meal_planner/core/api/api_client.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/core/storage/cache_store.dart';
import 'package:meal_planner/features/recipes/recipe.dart';
import 'package:meal_planner/features/recipes/recipe_repository.dart';
import 'package:meal_planner/features/recipes/recipe_result.dart';

class HttpRecipeRepository implements RecipeRepository {
  HttpRecipeRepository(this._api, this._cache);

  final ApiClient _api;
  final CacheStore _cache;

  static const _basePath = '/api/json/v1/1';
  static const _cacheName = 'recipes_cache.json';

  @override
  Future<RecipeResult> search(String query) async {
    final params = query.isEmpty ? {'f': 'c'} : {'s': query};
    try {
      final json = await _api.getJson('$_basePath/search.php', query: params);
      final items = _parseMeals(json);
      // Кэшируем только основной список (пустой запрос): он нужен оффлайн.
      if (query.isEmpty && items.isNotEmpty) {
        await _saveCache(json as Map<String, dynamic>);
      }
      return RecipeResult(items: items);
    } on NoConnectionException {
      final cached = await _readCache(query);
      if (cached == null) rethrow;
      return cached;
    }
  }

  @override
  Future<Recipe> getById(String id) async {
    final json = await _api.getJson('$_basePath/lookup.php', query: {'i': id});
    final found = _parseMeals(json);
    if (found.isEmpty) throw const NotFoundException();
    return found.first;
  }

  Future<void> _saveCache(Map<String, dynamic> json) async {
    try {
      final body = jsonEncode({
        'savedAt': DateTime.now().toIso8601String(),
        'meals': json['meals'],
      });
      await _cache.write(_cacheName, body);
    } on Exception catch (e) {
      log('cache: could not save the list ($e)', name: 'cache');
    }
  }

  /// Сохранённый список (при поиске оффлайн фильтруем его по названию).
  /// Нет кэша или он повреждён: null, и экран покажет обычную ошибку.
  Future<RecipeResult?> _readCache(String query) async {
    try {
      final text = await _cache.read(_cacheName);
      if (text == null) return null;
      final data = jsonDecode(text) as Map<String, dynamic>;
      final savedAt = DateTime.parse(data['savedAt'] as String);
      final all = _parseMeals({'meals': data['meals']});
      final q = query.toLowerCase();
      final items = q.isEmpty
          ? all
          : all.where((r) => r.name.toLowerCase().contains(q)).toList();
      return RecipeResult(items: items, savedAt: savedAt);
    } on FormatException catch (e) {
      log('cache: field "savedAt" or JSON is broken ($e)', name: 'cache');
      return null;
    } on TypeError catch (e) {
      log('cache: a field has a wrong type ($e)', name: 'cache');
      return null;
    } on ApiException catch (e) {
      log('cache: saved list is invalid ($e)', name: 'cache');
      return null;
    }
  }

  List<Recipe> _parseMeals(dynamic json) {
    if (json is! Map<String, dynamic>) {
      throw const BadResponseException('recipes: the answer is not an object');
    }
    final meals = json['meals'];
    if (meals == null) return [];
    if (meals is! List) {
      throw const BadResponseException('recipes: field "meals" is not a list');
    }
    try {
      return meals
          .map((item) => Recipe.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TypeError catch (e) {
      throw BadResponseException('recipes: a field has a wrong type ($e)');
    }
  }
}