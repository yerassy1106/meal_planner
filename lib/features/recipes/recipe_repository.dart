import 'package:meal_planner/features/recipes/recipe.dart';
import 'package:meal_planner/features/recipes/recipe_result.dart';

abstract interface class RecipeRepository {
  Future<RecipeResult> search(String query);
  Future<Recipe> getById(String id);
}