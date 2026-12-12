import 'package:meal_planner/features/recipes/recipe.dart';

/// Ответ поиска: список и, если сети нет, время сохранения кэша.
class RecipeResult {
  const RecipeResult({required this.items, this.savedAt});

  final List<Recipe> items;

  /// Не null: сети нет, показан сохранённый список, сохранён в это время.
  final DateTime? savedAt;

  bool get isStale => savedAt != null;
}