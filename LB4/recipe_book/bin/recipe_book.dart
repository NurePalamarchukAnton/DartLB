import 'dart:io';

import 'package:recipe_book/recipe_book.dart';

Future<void> main(List<String> arguments) async {
  exitCode = await runCli(arguments);
}
