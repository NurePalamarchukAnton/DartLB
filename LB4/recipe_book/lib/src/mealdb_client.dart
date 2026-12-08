import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'difficulty.dart';
import 'ingredient.dart';
import 'recipe.dart';
import 'recipe_json.dart';

/// Клієнт відкритого TheMealDB API (без ключа).
class MealDbClient {
  /// Створює клієнт.
  ///
  /// Якщо [client] не передано, на час запиту створюється власний
  /// `http.Client`, який закривається в `finally`. [baseUrl] дозволяє
  /// підмінити хост у тесті.
  MealDbClient({
    http.Client? client,
    this.baseUrl = 'https://www.themealdb.com',
  }) : _client = client,
       _ownsClient = client == null;

  final http.Client? _client;
  final bool _ownsClient;

  /// Базова адреса API без завершального слеша.
  final String baseUrl;

  /// Пошук страв за назвою.
  Future<List<Recipe>> searchMeals(String query) async {
    final uri = Uri.parse('$baseUrl/api/json/v1/1/search.php')
        .replace(queryParameters: {'s': query});
    final client = _client ?? http.Client();

    try {
      final response = await client.get(uri);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'неочікуваний статус ${response.statusCode}',
          uri: uri,
        );
      }
      final decoded = jsonDecode(response.body);
      if (decoded is! Map) {
        throw const FormatException('очікувано JSON-об’єкт');
      }
      final meals = decoded['meals'];
      if (meals == null) {
        return [];
      }
      if (meals is! List) {
        throw const FormatException('поле meals має бути масивом');
      }
      return [for (final item in meals) _mapMeal(jsonObject(item, 'meal'))];
    } on SocketException catch (error) {
      throw NetworkException('немає з’єднання: $error');
    } on http.ClientException catch (error) {
      throw NetworkException('помилка клієнта: $error');
    } on TypeError catch (error) {
      throw FormatException('некоректне тіло відповіді: $error');
    } finally {
      if (_ownsClient) {
        client.close();
      }
    }
  }

  Recipe _mapMeal(Map<String, Object?> meal) {
    final title = meal['strMeal'] as String? ?? 'Unknown';
    final cuisine = meal['strArea'] as String? ?? 'Other';
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (meal['strIngredient$i'] as String?)?.trim() ?? '';
      final measure = (meal['strMeasure$i'] as String?)?.trim() ?? '';
      if (name.isEmpty) {
        continue;
      }
      ingredients.add(Ingredient(name, _parseAmount(measure)));
    }
    return Recipe(title, cuisine, 45, Difficulty.medium, ingredients);
  }

  double _parseAmount(String measure) {
    final match = RegExp(r'(\d+(\.\d+)?)').firstMatch(measure);
    final raw = match?.group(1);
    if (raw == null) {
      return 1;
    }
    return double.tryParse(raw) ?? 1;
  }
}

/// Мережева відмова.
class NetworkException implements Exception {
  /// Створює відмову з текстом [message].
  NetworkException(this.message);

  /// Текст відмови для stderr.
  final String message;
  @override
  String toString() => 'NetworkException: $message';
}
