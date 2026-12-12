import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_entry.dart';
import 'package:meal_planner/features/meal_plan/meal_plan_repository.dart';
import 'package:meal_planner/features/recipes/recipe.dart';
import 'package:meal_planner/features/recipes/recipe_repository.dart';
import 'package:meal_planner/features/recipes/recipe_result.dart';

MealPlanEntry makeEntry(
  String id, {
  String recipeId = '1',
  String name = 'Chicken Handi',
  DateTime? day,
}) {
  return MealPlanEntry(
    id: id,
    recipeId: recipeId,
    recipeName: name,
    day: day ?? DateTime.now(),
    mealType: 'Dinner',
    servings: 2,
    done: false,
  );
}

Recipe makeRecipe(String id, {String name = 'Chicken Handi'}) {
  return Recipe(
    id: id,
    name: name,
    category: 'Chicken',
    area: 'Indian',
    instructions: 'Cook.',
    thumbnail: '',
    ingredients: const [],
  );
}

/// План в памяти. Если задать error, любой запрос бросит эту ошибку.
class StubPlanRepository implements MealPlanRepository {
  StubPlanRepository({List<MealPlanEntry>? items}) : items = items ?? [];

  final List<MealPlanEntry> items;
  ApiException? error;

  void _check() {
    final e = error;
    if (e != null) throw e;
  }

  @override
  Future<List<MealPlanEntry>> getAll() async {
    _check();
    return List.of(items);
  }

  @override
  Future<MealPlanEntry> getById(String id) async {
    _check();
    return items.firstWhere(
      (e) => e.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }

  @override
  Future<MealPlanEntry> create(MealPlanEntry entry) async {
    _check();
    final created = entry.copyWith(id: 'n${items.length + 1}');
    items.add(created);
    return created;
  }

  @override
  Future<MealPlanEntry> update(MealPlanEntry entry) async {
    _check();
    final index = items.indexWhere((e) => e.id == entry.id);
    if (index == -1) throw const NotFoundException();
    items[index] = entry;
    return entry;
  }

  @override
  Future<void> delete(String id) async {
    _check();
    final before = items.length;
    items.removeWhere((e) => e.id == id);
    if (items.length == before) throw const NotFoundException();
  }
}

/// Каталог в памяти. onSearch позволяет подменить ответ (для гонки запросов).
class StubRecipeRepository implements RecipeRepository {
  StubRecipeRepository({List<Recipe>? items}) : items = items ?? [];

  List<Recipe> items;
  ApiException? error;
  Future<RecipeResult> Function(String query)? onSearch;

  void _check() {
    final e = error;
    if (e != null) throw e;
  }

  @override
  Future<RecipeResult> search(String query) async {
    final handler = onSearch;
    if (handler != null) return handler(query);
    _check();
    return RecipeResult(items: List.of(items));
  }

  @override
  Future<Recipe> getById(String id) async {
    _check();
    return items.firstWhere(
      (r) => r.id == id,
      orElse: () => throw const NotFoundException(),
    );
  }
}