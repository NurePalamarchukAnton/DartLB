import 'difficulty.dart';
import 'entity.dart';
import 'ingredient.dart';
import 'sample_data.dart';

/// Незмінний рецепт (первинний конструктор Dart 3.13).
///
/// Усі поля остаточні, методів зміни стану немає. Журнал оновлень веде
/// окрема сутність `CatalogEntry` через домішку `Auditable`: рецепт її
/// не підмішує, бо `touch` перезаписує час і ламає незмінність.
// Первинний конструктор не має окремого doc-вузла: опис стоїть на класі.
// ignore: public_member_api_docs
final class Recipe(
  /// Назва страви.
  final String title,

  /// Кухня, до якої належить страва.
  final String cuisine,

  /// Час приготування в хвилинах.
  final int cookMinutes,

  /// Рівень складності.
  final Difficulty difficulty,

  /// Склад страви. Після створення список не змінюють.
  final List<Ingredient> ingredients,
) extends Entity {
  static final Map<String, Recipe> _cache = {};

  /// Бізнес-ключ для сховища і HTTP: назва та кухня.
  ///
  /// Час і склад у ключ не входять. Два різні рецепти з тією самою парою
  /// назва/кухня мають однаковий [id], але фабрика [Recipe.cached] їх не
  /// склеює: кеш ключується повним вмістом запису.
  @override
  String get id => '$title#$cuisine';

  /// Час у годинах.
  double get cookHours => cookMinutes / 60;

  /// Кількість інгредієнтів.
  int get ingredientCount => ingredients.length;

  /// Іменований конструктор з CSV.
  ///
  /// Формат рядка задано константами в `sample_data.dart`.
  factory Recipe.fromCsv(String line) {
    final parts = line.split(fieldSeparator);
    if (parts.length != expectedFieldCount) {
      throw FormatException(
        'очікувано $expectedFieldCount полів, отримано ${parts.length}',
      );
    }
    final cookMinutes = int.tryParse(parts[2].trim());
    if (cookMinutes == null) {
      throw FormatException('некоректний час: ${parts[2]}');
    }
    final difficulty = Difficulty.fromLabel(parts[3].trim());
    final parsed = <Ingredient>[];
    for (final chunk in parts[4].split(ingredientSeparator)) {
      final pair = chunk.split(amountSeparator);
      if (pair.length != 2) {
        throw FormatException('некоректний інгредієнт: $chunk');
      }
      final amount = double.tryParse(pair[1].trim());
      if (amount == null) {
        throw FormatException('некоректна кількість: ${pair[1]}');
      }
      parsed.add(Ingredient(pair[0].trim(), amount));
    }
    return Recipe.cached(
      title: parts[0].trim(),
      cuisine: parts[1].trim(),
      cookMinutes: cookMinutes,
      difficulty: difficulty,
      ingredients: List.unmodifiable(parsed),
    );
  }

  /// Повертає вже створений екземпляр лише коли збігається весь вміст.
  ///
  /// Ключ кешу включає час, складність і склад. Однаковий [id] при іншому
  /// часі чи інгредієнтах дає новий об’єкт, а не раніше збережений.
  factory Recipe.cached({
    required String title,
    required String cuisine,
    required int cookMinutes,
    required Difficulty difficulty,
    required List<Ingredient> ingredients,
  }) {
    final key = _contentKey(
      title: title,
      cuisine: cuisine,
      cookMinutes: cookMinutes,
      difficulty: difficulty,
      ingredients: ingredients,
    );
    final existing = _cache[key];
    if (existing != null) {
      return existing;
    }
    final recipe = Recipe(title, cuisine, cookMinutes, difficulty, ingredients);
    _cache[key] = recipe;
    return recipe;
  }

  static String _contentKey({
    required String title,
    required String cuisine,
    required int cookMinutes,
    required Difficulty difficulty,
    required List<Ingredient> ingredients,
  }) {
    final composition = ingredients
        .map((item) => '${item.name}:${item.amount}')
        .join(ingredientSeparator);
    return '$title#$cuisine#$cookMinutes#${difficulty.label}#$composition';
  }

  /// Порівняння за всіма полями. Склад звіряється через [Ingredient.==].
  @override
  bool operator ==(Object other) =>
      other is Recipe &&
      other.title == title &&
      other.cuisine == cuisine &&
      other.cookMinutes == cookMinutes &&
      other.difficulty == difficulty &&
      _sameIngredients(other.ingredients);

  bool _sameIngredients(List<Ingredient> other) {
    if (other.length != ingredients.length) {
      return false;
    }
    for (var i = 0; i < ingredients.length; i++) {
      if (ingredients[i] != other[i]) {
        return false;
      }
    }
    return true;
  }

  /// Хеш узгоджений з [operator ==].
  @override
  int get hashCode => Object.hash(
    title,
    cuisine,
    cookMinutes,
    difficulty,
    Object.hashAll(ingredients),
  );

  @override
  String toString() =>
      'Recipe($title, $cuisine, $cookMinutes, ${difficulty.label})';
}
