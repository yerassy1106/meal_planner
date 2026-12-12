import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';

void main() {
  Map<String, dynamic> json() => {
        'id': '7',
        'recipeId': '1',
        'recipeName': 'Chicken Handi',
        'day': '2026-12-10T00:00:00.000',
        'mealType': 'Dinner',
        'servings': 2,
        'done': false,
        'note': '  ',
      };

  test('fromJson: valid json', () {
    final entry = MealPlanEntry.fromJson(json());
    expect(entry.id, '7');
    expect(entry.day, DateTime(2026, 12, 10));
    expect(entry.servings, 2);
    expect(entry.note, isNull);
  });

  test('fromJson: wrong type of servings throws TypeError', () {
    final bad = json()..['servings'] = 'two';
    expect(() => MealPlanEntry.fromJson(bad), throwsA(isA<TypeError>()));
  });

  test('fromJson: bad date throws FormatException', () {
    final bad = json()..['day'] = 'Monday';
    expect(() => MealPlanEntry.fromJson(bad), throwsFormatException);
  });
}