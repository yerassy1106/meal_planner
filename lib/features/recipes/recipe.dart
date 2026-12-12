import 'package:meal_planner/features/recipes/ingredient.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.ingredients,
    this.tags,
    this.youtube,
  });

  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final String? tags;
  final String? youtube; // ссылка на видео, может быть null
  final List<Ingredient> ingredients;

  int get ingredientCount => ingredients.length;

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] as String?)?.trim() ?? '';
      if (name.isEmpty) continue;
      final measure = (json['strMeasure$i'] as String?)?.trim() ?? '';
      ingredients.add(Ingredient.fromJson({'name': name, 'measure': measure}));
    }
    final youtube = (json['strYoutube'] as String?)?.trim();
    return Recipe(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      category: json['strCategory'] as String? ?? '',
      area: json['strArea'] as String? ?? '',
      instructions: json['strInstructions'] as String? ?? '',
      thumbnail: json['strMealThumb'] as String? ?? '',
      tags: json['strTags'] as String?,
      youtube: (youtube == null || youtube.isEmpty) ? null : youtube,
      ingredients: ingredients,
    );
  }
}