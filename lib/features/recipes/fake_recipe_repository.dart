import 'package:meal_planner/core/api/api_exception.dart';
import 'package:meal_planner/features/recipes/ingredient.dart';
import 'package:meal_planner/features/recipes/recipe.dart';
import 'package:meal_planner/features/recipes/recipe_repository.dart';
import 'package:meal_planner/features/recipes/recipe_result.dart';

class FakeRecipeRepository implements RecipeRepository {
  FakeRecipeRepository({
    this.shouldFail = false,
    this.isEmpty = false,
    this.stale = false,
  });

  /// Если true, запросы выбрасывают ошибку (проверяем состояние «ошибка»).
  final bool shouldFail;

  /// Если true, поиск возвращает пустой список (состояние «пусто»).
  final bool isEmpty;

  /// Если true, список приходит «из кэша двухчасовой давности» (баннер).
  final bool stale;

  static const _recipes = [
    Recipe(
      id: '1',
      name: 'Chicken Handi',
      category: 'Chicken',
      area: 'Indian',
      instructions: 'Cook the chicken with spices.',
      thumbnail: '',
      ingredients: [
        Ingredient(name: 'Chicken', measure: '1.2 kg'),
        Ingredient(name: 'Onion', measure: '5 thinly sliced'),
      ],
    ),
    Recipe(
      id: '2',
      name: 'Beef Stew',
      category: 'Beef',
      area: 'British',
      instructions: 'Slowly cook beef with vegetables.',
      thumbnail: '',
      ingredients: [
        Ingredient(name: 'Beef', measure: '1 kg'),
        Ingredient(name: 'Carrot', measure: '3'),
        Ingredient(name: 'Potato', measure: '4'),
      ],
    ),
    Recipe(
      id: '3',
      name: 'Pasta Carbonara',
      category: 'Pasta',
      area: 'Italian',
      instructions: 'Mix pasta with eggs and cheese.',
      thumbnail: '',
      youtube: 'https://www.youtube.com/results?search_query=chicken+handi',
      ingredients: [
        Ingredient(name: 'Spaghetti', measure: '400 g'),
        Ingredient(name: 'Egg', measure: '3'),
      ],
    ),
  ];

  @override
  Future<RecipeResult> search(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    if (shouldFail) throw const ServerException('Fake server error');
    if (isEmpty) return const RecipeResult(items: []);
    final q = query.toLowerCase();
    final items =
        _recipes.where((r) => r.name.toLowerCase().contains(q)).toList();
    final savedAt =
        stale ? DateTime.now().subtract(const Duration(hours: 2)) : null;
    return RecipeResult(items: items, savedAt: savedAt);
  }

  @override
  Future<Recipe> getById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (shouldFail) throw const ServerException('Fake server error');
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    throw const NotFoundException();
  }
}