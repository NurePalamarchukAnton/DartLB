import 'dart:io';

import 'package:recipe_book/recipe_book.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main(List<String> arguments) async {
  final repo = Repository<Recipe>();
  final store = RecipeStore(Directory.current.path);
  try {
    for (final recipe in await store.load()) {
      repo.add(recipe);
    }
  } on FormatException catch (error) {
    stderr.writeln('дані: $error');
    exitCode = 1;
    return;
  } on FileSystemException catch (error) {
    stderr.writeln('файл: $error');
    exitCode = 1;
    return;
  }

  final handler = buildServiceHandler(repo);
  final server = await shelf_io.serve(
    handler,
    InternetAddress.loopbackIPv4,
    8080,
  );
  final root = 'http://${server.address.host}:${server.port}';
  print('Сервер слухає $root');
  print('Сторінка демонстрації $root/');
}
