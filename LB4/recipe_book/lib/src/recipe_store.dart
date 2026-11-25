import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'recipe.dart';
import 'recipe_json.dart';

/// Файлове JSON-сховище рецептів.
class RecipeStore {
  /// Сховище відносно каталогу [rootDir].
  RecipeStore(this.rootDir);

  /// Корінь проєкту, від якого будуються шляхи через `p.join`.
  final String rootDir;

  /// Шлях JSON-файлу рецептів.
  String get dataPath => p.join(rootDir, 'data', 'recipes.json');

  /// Шлях текстового дампу для потокового читання.
  String get dumpPath => p.join(rootDir, 'data', 'recipes_dump.txt');

  /// Завантажує рецепти з JSON. Порожній список, якщо файлу ще немає.
  Future<List<Recipe>> load() async {
    final file = File(dataPath);
    if (!file.existsSync()) {
      return [];
    }
    final raw = jsonDecode(await file.readAsString());
    if (raw is! List) {
      throw const FormatException('корінь JSON має бути масивом');
    }
    return [
      for (final item in raw)
        RecipeJson.fromJson(Map<String, Object?>.from(item as Map)),
    ];
  }

  /// Записує [recipes] у JSON з відступами.
  Future<void> save(List<Recipe> recipes) async {
    final file = File(dataPath);
    await file.parent.create(recursive: true);
    final payload = recipes.map((r) => r.toJson()).toList();
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
  }

  /// Пише короткий текстовий дамп: назва, кухня, час.
  Future<void> saveDump(List<Recipe> recipes) async {
    final file = File(dumpPath);
    await file.parent.create(recursive: true);
    final sink = file.openWrite();
    for (final recipe in recipes) {
      sink.writeln('${recipe.title};${recipe.cuisine};${recipe.cookMinutes}');
    }
    await sink.close();
  }

  /// Рядки файлу [relativePath] без завантаження файлу цілком у пам’ять.
  Stream<String> readLines(String relativePath) {
    final file = File(p.join(rootDir, relativePath));
    return file
        .openRead()
        .transform(utf8.decoder)
        .transform(const LineSplitter());
  }

  /// Кількість рядків дампу, прочитаних через [readLines].
  Future<int> countDumpLines() async {
    var count = 0;
    await for (final _ in readLines(p.join('data', 'recipes_dump.txt'))) {
      count += 1;
    }
    return count;
  }
}
