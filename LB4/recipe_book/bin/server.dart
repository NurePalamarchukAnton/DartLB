import 'dart:io';

import 'package:recipe_book/recipe_book.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

Future<void> main(List<String> arguments) async {
  final repo = Repository<Recipe>();
  final store = RecipeStore(Directory.current.path);
  for (final recipe in await store.load()) {
    repo.add(recipe);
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
