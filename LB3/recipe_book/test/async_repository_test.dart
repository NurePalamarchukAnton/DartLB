import 'package:recipe_book/recipe_book.dart';
import 'package:test/test.dart';

void main() {
  group('AsyncRecipeRepository', () {
    late AsyncRecipeRepository<Recipe> repo;
    late Recipe recipe;

    setUp(() {
      repo = AsyncRecipeRepository<Recipe>(
        loadDelay: Duration.zero,
        watchDelay: Duration.zero,
      );
      recipe = Recipe.fromCsv('Borscht;Ukrainian;90;medium;beet:2|potato:3');
    });

    tearDown(() async {
      await repo.dispose();
    });

    test('save і load', () async {
      await repo.save(recipe);
      expect(await repo.load(recipe.id), recipe);
    });

    test('load null', () async {
      expect(await repo.load('missing'), isNull);
    });

    test('delete false', () async {
      expect(await repo.delete('missing'), isFalse);
    });

    test('delete true', () async {
      await repo.save(recipe);
      expect(await repo.delete(recipe.id), isTrue);
    });

    test('watchAll порядок', () async {
      final second = Recipe.fromCsv('Guacamole;Mexican;15;easy;avocado:3');
      await repo.save(recipe);
      await repo.save(second);
      await expectLater(
        repo.watchAll().map((item) => item.title),
        emitsInOrder(['Borscht', 'Guacamole', emitsDone]),
      );
    });

    test('помилка save', () async {
      final failing = AsyncRecipeRepository<Recipe>(
        loadDelay: Duration.zero,
        watchDelay: Duration.zero,
        failSave: true,
      );
      addTearDown(failing.dispose);

      await expectLater(failing.save(recipe), throwsStateError);
    });

    test('події каталогу save і delete', () async {
      final second = Recipe.fromCsv('Guacamole;Mexican;15;easy;avocado:3');
      final labels = <String>[];
      final sub = repo.events.listen((event) => labels.add(event.label));
      addTearDown(sub.cancel);

      await repo.save(recipe);
      await repo.save(recipe);
      await repo.save(second);
      await repo.delete(recipe.id);
      await Future<void>.delayed(Duration.zero);

      expect(labels, [
        'added:${recipe.id}',
        'updated:${recipe.id}',
        'added:${second.id}',
        'removed:${recipe.id}',
      ]);
    });
  });

  group('Isolate', () {
    test('countPrimesInIsolate збігається з локальним', () async {
      const limit = 20000;
      final local = countPrimes(limit);
      final remote = await countPrimesInIsolate(limit);
      expect(remote, local);
      expect(remote, greaterThan(0));
    });
  });
}
