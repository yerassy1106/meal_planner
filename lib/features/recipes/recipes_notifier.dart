import 'package:flutter/foundation.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/recipes/recipe.dart';
import 'package:meal_planner/features/recipes/recipe_repository.dart';

class RecipesNotifier extends ChangeNotifier {
  RecipesNotifier(this._repository);

  final RecipeRepository _repository;

  bool _loading = true;
  ApiException? _error;
  List<Recipe> _items = [];
  DateTime? _staleSince;
  int _requestId = 0;

  bool get loading => _loading;
  ApiException? get error => _error;
  List<Recipe> get items => _items;

  /// Не null: сети нет, список взят из кэша, сохранённого в это время.
  DateTime? get staleSince => _staleSince;

  /// Обычная загрузка: на весь экран большой спиннер.
  Future<void> load([String query = '']) => _fetch(query, spinner: true);

  /// Потянули список вниз: спиннер рисует RefreshIndicator, список остаётся.
  Future<void> refresh([String query = '']) => _fetch(query, spinner: false);

  Future<void> _fetch(String query, {required bool spinner}) async {
    final id = ++_requestId;
    if (spinner) {
      _loading = true;
      _error = null;
      notifyListeners();
    }
    try {
      final result = await _repository.search(query);
      if (id != _requestId) return;
      _items = result.items;
      _staleSince = result.savedAt;
      _error = null;
    } on ApiException catch (e) {
      if (id != _requestId) return;
      _error = e;
      _staleSince = null;
    }
    _loading = false;
    notifyListeners();
  }
}