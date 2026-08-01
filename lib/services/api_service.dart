import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/recipe.dart';

class ApiService {
  /// Search / list recipes. Pass [type] as 'breakfast', 'main course',
  /// 'lunch', or leave empty for all/popular recipes.
  static Future<List<Recipe>> searchRecipes({
    String query = '',
    String type = '',
    int number = 20,
  }) async {
    final params = {
      'apiKey': ApiConfig.apiKey,
      'addRecipeInformation': 'true',
      'addRecipeNutrition': 'true',
      'number': '$number',
      if (query.isNotEmpty) 'query': query,
      if (type.isNotEmpty) 'type': type,
      'sort': query.isEmpty ? 'popularity' : 'meta-score',
    };
    final url = Uri.parse('${ApiConfig.baseUrl}/complexSearch')
        .replace(queryParameters: params);

    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final List results = data['results'] ?? [];
      return results
          .map((e) => Recipe.fromComplexSearchJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
          'Failed to load recipes (status ${res.statusCode}): ${res.body}');
    }
  }

  /// Fetch full details for a single recipe (ingredients, description, etc).
  static Future<Recipe> getRecipeDetail(int id) async {
    final url = Uri.parse('${ApiConfig.baseUrl}/$id/information').replace(
      queryParameters: {
        'apiKey': ApiConfig.apiKey,
        'includeNutrition': 'true',
      },
    );
    final res = await http.get(url);
    if (res.statusCode == 200) {
      return Recipe.fromDetailJson(jsonDecode(res.body));
    } else {
      throw Exception(
          'Failed to load recipe detail (status ${res.statusCode}): ${res.body}');
    }
  }

  /// "Recipes of the Week" — random recipe picks.
  static Future<List<Recipe>> getRandomRecipes({int number = 6}) async {
    final url = Uri.parse('https://api.spoonacular.com/recipes/random')
        .replace(queryParameters: {
      'apiKey': ApiConfig.apiKey,
      'number': '$number',
    });
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final List recipes = data['recipes'] ?? [];
      return recipes
          .map((e) => Recipe.fromDetailJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
          'Failed to load random recipes (status ${res.statusCode}): ${res.body}');
    }
  }
}
