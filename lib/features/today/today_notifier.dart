import 'package:flutter/foundation.dart';
import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_repository.dart';
import 'package:meal_planner/features/recipes/recipe.dart';
import 'package:meal_planner/features/recipes/recipe_repository.dart';
import 'package:meal_planner/features/today/today_item.dart';

class TodayNotifier extends ChangeNotifier {
  TodayNotifier(this._plan, this._recipes, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  final MealPlanRepository _plan;
  final RecipeRepository _recipes;
  final DateTime Function() _clock;

  bool _loading = true;
  ApiException? _error;
  List<TodayItem> _items = [];

  bool get loading => _loading;
  ApiException? get error => _error;
  List<TodayItem> get items => _items;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final all = await _plan.getAll();
      final todays = TodayItem.entriesOn(_clock(), all);
      final ids = {
        for (final e in todays)
          if (e.recipeId.isNotEmpty) e.recipeId,
      };
      final found = await Future.wait(ids.map(_find));
      final recipes = {
        for (final r in found.nonNulls) r.id: r,
      };
      _items = TodayItem.join(todays, recipes);
    } on ApiException catch (e) {
      _error = e;
    }
    _loading = false;
    notifyListeners();
  }

  /// Нет рецепта в каталоге: не ошибка экрана, запись просто без деталей.
  Future<Recipe?> _find(String id) async {
    try {
      return await _recipes.getById(id);
    } on NotFoundException {
      return null;
    }
  }
}