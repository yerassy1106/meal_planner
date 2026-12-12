class Ingredient {
  const Ingredient({required this.name, required this.measure});

  final String name;
  final String measure;

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      name: json['name'] as String,
      measure: json['measure'] as String,
    );
  }
}