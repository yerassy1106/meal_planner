class MealPlanEntry {
  const MealPlanEntry({
    required this.id,
    required this.recipeId,
    required this.recipeName,
    required this.day,
    required this.mealType,
    required this.servings,
    required this.done,
    this.note,
  });

  final String id;
  final String recipeId;
  final String recipeName;
  final DateTime day;
  final String mealType;
  final int servings;
  final bool done;
  final String? note;

  factory MealPlanEntry.fromJson(Map<String, dynamic> json) {
    final note = (json['note'] as String?)?.trim();
    return MealPlanEntry(
      id: json['id'].toString(),
      recipeId: json['recipeId'] as String,
      recipeName: json['recipeName'] as String,
      day: DateTime.parse(json['day'] as String),
      mealType: json['mealType'] as String,
      servings: (json['servings'] as num).toInt(),
      done: json['done'] as bool? ?? false,
      note: (note == null || note.isEmpty) ? null : note,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipeId': recipeId,
      'recipeName': recipeName,
      'day': day.toIso8601String(),
      'mealType': mealType,
      'servings': servings,
      'done': done,
      'note': note,
    };
  }

  MealPlanEntry copyWith({
    String? id,
    String? recipeId,
    String? recipeName,
    DateTime? day,
    String? mealType,
    int? servings,
    bool? done,
    String? note,
  }) {
    return MealPlanEntry(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      recipeName: recipeName ?? this.recipeName,
      day: day ?? this.day,
      mealType: mealType ?? this.mealType,
      servings: servings ?? this.servings,
      done: done ?? this.done,
      note: note ?? this.note,
    );
  }
}