import 'package:flutter_test/flutter_test.dart';
import 'package:meal_planner/features/recipes/recipe.dart';

void main() {
  Map<String, dynamic> json() => {
        'idMeal': '1',
        'strMeal': 'Chicken Handi',
        'strCategory': 'Chicken',
        'strArea': 'Indian',
        'strInstructions': 'Cook.',
        'strMealThumb': '',
        'strYoutube': '',
        'strIngredient1': 'Chicken',
        'strMeasure1': '1 kg',
        'strIngredient2': '',
        'strMeasure2': '',
      };

  test('fromJson: valid json', () {
    final recipe = Recipe.fromJson(json());
    expect(recipe.name, 'Chicken Handi');
    expect(recipe.ingredientCount, 1);
    expect(recipe.ingredients.first.measure, '1 kg');
    expect(recipe.youtube, isNull);
  });

  test('fromJson: wrong type of idMeal throws TypeError', () {
    final bad = json()..['idMeal'] = 5;
    expect(() => Recipe.fromJson(bad), throwsA(isA<TypeError>()));
  });
}