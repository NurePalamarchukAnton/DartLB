import 'difficulty.dart';
import 'ingredient.dart';
import 'recipe.dart';

/// Серіалізація [Recipe] у JSON.
extension RecipeJson on Recipe {
  /// JSON-мапа.
  Map<String, Object?> toJson() => {
    'title': title,
    'cuisine': cuisine,
    'cookMinutes': cookMinutes,
    'difficulty': difficulty.label,
    'ingredients': ingredients.map((e) => e.toJson()).toList(),
  };

  /// Створення з JSON з явними приведеннями.
  static Recipe fromJson(Map<String, Object?> json) {
    final rawIngredients = json['ingredients'] as List;
    return Recipe(
      json['title'] as String,
      json['cuisine'] as String,
      (json['cookMinutes'] as num).toInt(),
      Difficulty.fromLabel(json['difficulty'] as String),
      [
        for (final item in rawIngredients)
          Ingredient.fromJson(Map<String, Object?>.from(item as Map)),
      ],
    );
  }
}
