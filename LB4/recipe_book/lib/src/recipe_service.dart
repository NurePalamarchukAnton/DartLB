import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'demo_page.dart';
import 'recipe.dart';
import 'recipe_json.dart';
import 'repository.dart';

/// HTTP-маршрути книги рецептів.
Router buildRouter(Repository<Recipe> repo) {
  final router = Router();

  router.get('/', (Request request) {
    return Response.ok(
      buildDemoPage(),
      headers: {'content-type': 'text/html; charset=utf-8'},
    );
  });

  router.get('/items', (Request request) async {
    final cuisine = request.url.queryParameters['cuisine'];
    var items = repo.all.toList();
    if (cuisine != null && cuisine.isNotEmpty) {
      items = items.where((r) => r.cuisine == cuisine).toList();
    }
    return Response.ok(
      jsonEncode(items.map((r) => r.toJson()).toList()),
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });

  router.get('/items/<id>', (Request request, String id) async {
    final decodedId = Uri.decodeComponent(id);
    final recipe = repo.findById(decodedId);
    if (recipe == null) {
      return Response.notFound(
        jsonEncode({'error': 'not found'}),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
    return Response.ok(
      jsonEncode(recipe.toJson()),
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });

  router.post('/items', (Request request) async {
    try {
      final raw = jsonDecode(await request.readAsString());
      if (raw is! Map) {
        return Response(
          400,
          body: jsonEncode({'error': 'body must be object'}),
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }
      final recipe = RecipeJson.fromJson(Map<String, Object?>.from(raw));
      repo.add(recipe);
      return Response(
        201,
        body: jsonEncode(recipe.toJson()),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    } on FormatException catch (error) {
      return Response(
        400,
        body: jsonEncode({'error': error.message}),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    } on TypeError catch (error) {
      return Response(
        400,
        body: jsonEncode({'error': '$error'}),
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
  });

  return router;
}

/// Middleware журналювання.
Middleware logRequestsMiddleware() {
  return (Handler inner) {
    return (Request request) async {
      final watch = Stopwatch()..start();
      final response = await inner(request);
      watch.stop();
      print(
        '${request.method} ${request.requestedUri.path} -> '
        '${response.statusCode} (${watch.elapsedMilliseconds} мс)',
      );
      return response;
    };
  };
}

/// Повний handler сервісу.
Handler buildServiceHandler(Repository<Recipe> repo) {
  final cascade = Cascade().add(buildRouter(repo).call).handler;
  return const Pipeline()
      .addMiddleware(logRequestsMiddleware())
      .addHandler(cascade);
}
