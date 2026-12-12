import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';
import 'package:meal_planner/features/recipes/recipe.dart';
import 'package:meal_planner/features/today/today_item.dart';

MealPlanEntry _entry(String id, DateTime day, String meal, String recipeId) {
  return MealPlanEntry(
    id: id,
    recipeId: recipeId,
    recipeName: 'Dish $id',
    day: day,
    mealType: meal,
    servings: 1,
    done: false,
  );
}

void main() {
  final today = DateTime(2026, 12, 10);
  const soup = Recipe(
    id: '1',
    name: 'Soup',
    category: 'Veg',
    area: 'Kazakh',
    instructions: '',
    thumbnail: '',
    ingredients: [],
  );

  test('entriesOn keeps only that day and orders breakfast, lunch, dinner', () {
    final all = [
      _entry('a', today, 'Dinner', '1'),
      _entry('b', DateTime(2026, 12, 11), 'Lunch', '1'),
      _entry('c', today, 'Breakfast', '1'),
    ];
    final result = TodayItem.entriesOn(today, all);
    expect(result.map((e) => e.id), ['c', 'a']);
  });

  test('join attaches the recipe, or null when the catalogue has none', () {
    final entries = [
      _entry('a', today, 'Lunch', '1'),
      _entry('b', today, 'Dinner', '999'),
    ];
    final items = TodayItem.join(entries, {'1': soup});
    expect(items[0].recipe, soup);
    expect(items[0].title, 'Soup');
    expect(items[1].recipe, isNull);
    expect(items[1].title, 'Dish b');
  });
}