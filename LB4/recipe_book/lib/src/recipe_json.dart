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
  ///
  /// Невдале приведення типу (`TypeError`) перетворюється на
  /// [FormatException], щоб викликач міг обробити пошкоджені дані так само,
  /// як і інші помилки формату.
  static Recipe fromJson(Map<String, Object?> json) {
    try {
      final rawIngredients = json['ingredients'];
      if (rawIngredients is! List) {
        throw const FormatException('ingredients має бути масивом');
      }
      return Recipe(
        json['title'] as String,
        json['cuisine'] as String,
        (json['cookMinutes'] as num).toInt(),
        Difficulty.fromLabel(json['difficulty'] as String),
        [
          for (final item in rawIngredients)
            Ingredient.fromJson(jsonObject(item, 'інгредієнт')),
        ],
      );
    } on TypeError catch (error) {
      throw FormatException('некоректний JSON рецепта: $error');
    }
  }
}

/// Перевіряє, що [value] — JSON-об’єкт, інакше кидає [FormatException].
Map<String, Object?> jsonObject(Object? value, String label) {
  if (value is! Map) {
    throw FormatException('$label має бути об’єктом');
  }
  return Map<String, Object?>.from(value);
}
