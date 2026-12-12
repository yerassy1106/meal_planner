import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';
import 'package:meal_planner/features/recipes/recipe.dart';

/// Запись плана вместе с рецептом из каталога.
class TodayItem {
  const TodayItem({required this.entry, this.recipe});

  final MealPlanEntry entry;

  /// null: рецепта нет в каталоге (или запись создана без рецепта).
  final Recipe? recipe;

  static const _mealOrder = ['Breakfast', 'Lunch', 'Dinner'];

  String get title => recipe?.name ?? entry.recipeName;

  String? get details {
    final r = recipe;
    if (r == null) return null;
    return '${r.category} • ${r.area} • ${r.ingredientCount} ingr.';
  }

  /// Записи этого дня, по порядку: завтрак, обед, ужин.
  static List<MealPlanEntry> entriesOn(DateTime day, List<MealPlanEntry> all) {
    final result = all
        .where((e) =>
            e.day.year == day.year &&
            e.day.month == day.month &&
            e.day.day == day.day)
        .toList();
    result.sort(
      (a, b) => _mealOrder
          .indexOf(a.mealType)
          .compareTo(_mealOrder.indexOf(b.mealType)),
    );
    return result;
  }

  /// Соединение: к каждой записи плана добавляем рецепт по recipeId.
  static List<TodayItem> join(
    List<MealPlanEntry> entries,
    Map<String, Recipe> recipes,
  ) {
    return [
      for (final e in entries) TodayItem(entry: e, recipe: recipes[e.recipeId]),
    ];
  }
}