import 'dart:io';

import 'package:args/args.dart';

import 'mealdb_client.dart';
import 'recipe.dart';
import 'recipe_store.dart';
import 'sample_data.dart';

/// Парсер CLI.
ArgParser buildParser() {
  final parser = ArgParser()
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Довідка');

  parser.addCommand('list')
    ..addOption('cuisine', abbr: 'c', help: 'Фільтр за кухнею')
    ..addOption('limit', abbr: 'l', defaultsTo: '10')
    ..addFlag('help', abbr: 'h', negatable: false);

  parser.addCommand('fetch')
    ..addOption('query', abbr: 'q', defaultsTo: 'Arrabiata')
    ..addOption('limit', abbr: 'l', defaultsTo: '5')
    ..addFlag('help', abbr: 'h', negatable: false);

  parser.addCommand('seed').addFlag('help', abbr: 'h', negatable: false);
  return parser;
}

/// Точка входу CLI.
Future<int> runCli(List<String> arguments, {RecipeStore? store}) async {
  final parser = buildParser();
  ArgResults results;
  try {
    results = parser.parse(arguments);
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    _printHelp(parser);
    return 64;
  }

  if (results['help'] == true || arguments.isEmpty) {
    _printHelp(parser);
    return 0;
  }

  final recipeStore = store ?? RecipeStore(Directory.current.path);
  final command = results.command;
  if (command == null) {
    stderr.writeln('Вкажіть команду: list | fetch | seed');
    _printHelp(parser);
    return 64;
  }
  if (command['help'] == true) {
    final usage = parser.commands[command.name]?.usage;
    if (usage != null) {
      stdout.writeln(usage);
    }
    return 0;
  }

  switch (command.name) {
    case 'seed':
      return _seed(recipeStore);
    case 'list':
      final limit = int.tryParse(command['limit'] as String? ?? '10') ?? 10;
      return _list(
        recipeStore,
        cuisine: command['cuisine'] as String?,
        limit: limit,
      );
    case 'fetch':
      final limit = int.tryParse(command['limit'] as String? ?? '5') ?? 5;
      return _fetch(
        recipeStore,
        query: command['query'] as String? ?? 'Arrabiata',
        limit: limit,
      );
    default:
      stderr.writeln('Невідома команда');
      return 64;
  }
}

void _printHelp(ArgParser parser) {
  stdout.writeln('Команди: list, fetch, seed');
  stdout.writeln(parser.usage);
  for (final entry in parser.commands.entries) {
    stdout.writeln('\n${entry.key}:');
    stdout.writeln(entry.value.usage);
  }
}

Future<int> _seed(RecipeStore store) async {
  final recipes = <Recipe>[];
  for (final line in rawRecipeLines) {
    try {
      recipes.add(Recipe.fromCsv(line));
    } on FormatException {
      // skip
    }
  }
  await store.save(recipes);
  await store.saveDump(recipes);
  final dumpLines = await store.countDumpLines();
  stdout.writeln('Збережено ${recipes.length} у ${store.dataPath}');
  stdout.writeln('Потоково прочитано рядків дампу: $dumpLines');
  return 0;
}

Future<int> _list(
  RecipeStore store, {
  required String? cuisine,
  required int limit,
}) async {
  try {
    var recipes = await store.load();
    if (cuisine != null) {
      recipes = recipes.where((r) => r.cuisine == cuisine).toList();
    }
    for (final recipe in recipes.take(limit)) {
      stdout.writeln(
        '${recipe.title} | ${recipe.cuisine} | '
        '${recipe.cookMinutes} хв | ${recipe.difficulty.label}',
      );
    }
    return 0;
  } on FormatException catch (error) {
    stderr.writeln('дані: $error');
    return 1;
  } on FileSystemException catch (error) {
    stderr.writeln('файл: $error');
    return 1;
  }
}

Future<int> _fetch(
  RecipeStore store, {
  required String query,
  required int limit,
}) async {
  final client = MealDbClient();
  try {
    final remote = await client.searchMeals(query);
    final existing = await store.load();
    final chunk = remote.take(limit).toList();
    await store.save([...existing, ...chunk]);
    stdout.writeln('Додано ${chunk.length} записів з TheMealDB');
    return 0;
  } on NetworkException catch (error) {
    stderr.writeln('мережа: $error');
    return 1;
  } on HttpException catch (error) {
    stderr.writeln('HTTP: $error');
    return 1;
  } on FormatException catch (error) {
    stderr.writeln('формат: $error');
    return 1;
  } on FileSystemException catch (error) {
    stderr.writeln('файл: $error');
    return 1;
  }
}
