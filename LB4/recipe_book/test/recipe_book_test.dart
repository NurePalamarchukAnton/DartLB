// Тести не є публічним API пакета.
// ignore_for_file: public_member_api_docs

import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipe_book/recipe_book.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  group('серіалізація', () {
    test('toJson/fromJson', () {
      final recipe = Recipe.fromCsv(
        'Borscht;Ukrainian;90;medium;beet:2|potato:3',
      );
      expect(RecipeJson.fromJson(recipe.toJson()), recipe);
    });

    test('fromJson перетворює TypeError на FormatException', () {
      expect(
        () => RecipeJson.fromJson({
          'title': 1,
          'cuisine': 'Ukrainian',
          'cookMinutes': 90,
          'difficulty': 'medium',
          'ingredients': <Object?>[],
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('Ingredient рівний за назвою і кількістю', () {
      expect(Ingredient('beet', 2), Ingredient('beet', 2));
      expect(Ingredient('beet', 2).hashCode, Ingredient('beet', 2).hashCode);
      expect(Ingredient('beet', 2), isNot(Ingredient('beet', 3)));
    });
  });

  group('кеш рецепта', () {
    test('однаковий вміст повертає той самий екземпляр', () {
      final first = Recipe.cached(
        title: 'Twin',
        cuisine: 'Test',
        cookMinutes: 10,
        difficulty: Difficulty.easy,
        ingredients: [Ingredient('salt', 1)],
      );
      final again = Recipe.cached(
        title: 'Twin',
        cuisine: 'Test',
        cookMinutes: 10,
        difficulty: Difficulty.easy,
        ingredients: [Ingredient('salt', 1)],
      );
      expect(identical(first, again), isTrue);
    });

    test('той самий id і інший час не повертають перший рецепт', () {
      final first = Recipe.cached(
        title: 'TwinDish',
        cuisine: 'Test',
        cookMinutes: 10,
        difficulty: Difficulty.easy,
        ingredients: [Ingredient('a', 1)],
      );
      final second = Recipe.cached(
        title: 'TwinDish',
        cuisine: 'Test',
        cookMinutes: 99,
        difficulty: Difficulty.hard,
        ingredients: [Ingredient('b', 2)],
      );
      expect(identical(first, second), isFalse);
      expect(second.cookMinutes, 99);
      expect(second.ingredients.single, Ingredient('b', 2));
      expect(first.cookMinutes, 10);
      expect(first.id, second.id);
    });
  });

  group('сховище', () {
    test('RecipeStore save/load', () async {
      final dir = await Directory.systemTemp.createTemp('recipes_');
      final store = RecipeStore(dir.path);
      final recipe = Recipe.fromCsv(
        'Borscht;Ukrainian;90;medium;beet:2|potato:3',
      );
      await store.save([recipe]);
      expect(await store.load(), [recipe]);
      await dir.delete(recursive: true);
    });

    test(
      'RecipeStore load кидає FormatException на пошкоджений JSON',
      () async {
        final dir = await Directory.systemTemp.createTemp('recipes_bad_');
        addTearDown(() => dir.delete(recursive: true));
        final store = RecipeStore(dir.path);
        await Directory('${dir.path}/data').create(recursive: true);
        await File(store.dataPath).writeAsString('[1, 2, 3]');
        await expectLater(store.load(), throwsA(isA<FormatException>()));
      },
    );

    test('Repository findById', () {
      final repo = Repository<Recipe>();
      final recipe = Recipe.fromCsv(
        'Borscht;Ukrainian;90;medium;beet:2|potato:3',
      );
      repo.add(recipe);
      expect(repo.findById(recipe.id), recipe);
    });
  });

  group('CLI', () {
    test('команди list/fetch/seed', () {
      expect(
        buildParser().commands.keys,
        containsAll(['list', 'fetch', 'seed']),
      );
    });

    test('seed створює JSON', () async {
      final dir = await Directory.systemTemp.createTemp('recipes_cli_');
      final code = await runCli(['seed'], store: RecipeStore(dir.path));
      expect(code, 0);
      expect(File('${dir.path}/data/recipes.json').existsSync(), isTrue);
      await dir.delete(recursive: true);
    });

    test('list повертає 1 на пошкоджений JSON', () async {
      final dir = await Directory.systemTemp.createTemp('recipes_cli_bad_');
      final store = RecipeStore(dir.path);
      await Directory('${dir.path}/data').create(recursive: true);
      await File(store.dataPath).writeAsString('{"broken": true}');
      final code = await runCli(['list'], store: store);
      expect(code, 1);
      await dir.delete(recursive: true);
    });
  });

  group('MealDB клієнт', () {
    test('успішна відповідь', () async {
      final client = MealDbClient(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'meals': [
                {
                  'strMeal': 'Test Meal',
                  'strArea': 'Italian',
                  'strIngredient1': 'pasta',
                  'strMeasure1': '200g',
                  'strIngredient2': '',
                  'strMeasure2': '',
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      final recipes = await client.searchMeals('test');
      expect(recipes.single.title, 'Test Meal');
      expect(recipes.single.ingredients.single.name, 'pasta');
    });

    test('не 2xx', () async {
      final client = MealDbClient(
        client: MockClient((request) async => http.Response('nope', 500)),
      );
      expect(() => client.searchMeals('x'), throwsA(isA<HttpException>()));
    });

    test('елемент meals не об’єкт дає FormatException', () async {
      final client = MealDbClient(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode({
              'meals': [1, 2],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      expect(() => client.searchMeals('x'), throwsA(isA<FormatException>()));
    });
  });

  group('HTTP-сервіс', () {
    late Repository<Recipe> repo;
    late Handler handler;

    setUp(() {
      repo = Repository<Recipe>();
      repo.add(Recipe.fromCsv('Borscht;Ukrainian;90;medium;beet:2|potato:3'));
      handler = buildServiceHandler(repo);
    });

    test('GET / сторінка демонстрації', () async {
      final response = await handler(Request('GET', Uri.parse('http://x/')));
      expect(response.statusCode, 200);
      expect(response.headers['content-type'], contains('text/html'));
      expect(await response.readAsString(), contains('Книга'));
    });

    test('GET /items', () async {
      final response = await handler(
        Request('GET', Uri.parse('http://x/items')),
      );
      expect(response.statusCode, 200);
    });

    test('GET /items/<id> 404', () async {
      final response = await handler(
        Request('GET', Uri.parse('http://x/items/missing')),
      );
      expect(response.statusCode, 404);
    });

    test('POST bad body 400', () async {
      final response = await handler(
        Request('POST', Uri.parse('http://x/items'), body: '[]'),
      );
      expect(response.statusCode, 400);
    });

    test('POST create 201', () async {
      final response = await handler(
        Request(
          'POST',
          Uri.parse('http://x/items'),
          body: jsonEncode({
            'title': 'New',
            'cuisine': 'Test',
            'cookMinutes': 20,
            'difficulty': 'easy',
            'ingredients': [
              {'name': 'salt', 'amount': 1},
            ],
          }),
        ),
      );
      expect(response.statusCode, 201);
      expect(repo.findById('New#Test'), isNotNull);
    });
  });
}
