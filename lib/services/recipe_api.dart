import 'dart:convert';
import 'dart:io';

import '../models/recipe.dart';

class RecipeApi {
  static const _host = 'dummyjson.com';

  Future<List<Recipe>> getRecipes() async {
    final data = await _get('/recipes', {'limit': '0'});
    final recipes = _asMap(data)['recipes'];
    if (recipes is! List) {
      throw const FormatException(
        'A resposta não contém uma lista de receitas.',
      );
    }
    return recipes.map((item) => Recipe.fromJson(_asMap(item))).toList();
  }

  Future<List<Recipe>> searchRecipes(String query) async {
    final data = await _get('/recipes/search', {'q': query});
    final recipes = _asMap(data)['recipes'];
    if (recipes is! List) {
      throw const FormatException(
        'A resposta não contém uma lista de receitas.',
      );
    }
    return recipes.map((item) => Recipe.fromJson(_asMap(item))).toList();
  }

  Future<Recipe> getRecipe(int id) async {
    final data = await _get('/recipes/$id');
    return Recipe.fromJson(_asMap(data));
  }

  Future<Object?> _get(String path, [Map<String, String>? query]) async {
    final client = HttpClient();
    try {
      final uri = Uri.https(_host, path, query);
      final request = await client.getUrl(uri);
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      final response = await request.close();
      final body = await utf8.decoder.bind(response).join();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException(
          'A API respondeu com status ${response.statusCode}.',
          uri: uri,
        );
      }
      return jsonDecode(body);
    } finally {
      client.close(force: true);
    }
  }

  Map<String, Object?> _asMap(Object? value) {
    if (value is! Map) {
      throw const FormatException(
        'A resposta da API não tem o formato esperado.',
      );
    }
    return value.map<String, Object?>(
      (key, value) => MapEntry(key.toString(), value),
    );
  }
}
