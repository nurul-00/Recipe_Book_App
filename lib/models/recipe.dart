class Ingredient {
  final String name;
  final String image;
  final String amountText;

  Ingredient({
    required this.name,
    required this.image,
    required this.amountText,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    final amount = json['amount'] ?? 0;
    final unit = json['unit'] ?? '';
    return Ingredient(
      name: json['name'] ?? json['originalName'] ?? 'Ingredient',
      image: json['image'] != null
          ? 'https://spoonacular.com/cdn/ingredients_100x100/${json['image']}'
          : '',
      amountText: unit.toString().isEmpty
          ? '$amount'
          : '$amount $unit',
    );
  }
}

class Recipe {
  final int id;
  final String title;
  final String image;
  final double rating; // derived from spoonacularScore (0-100 -> 0-5)
  final String author; // spoonacular's sourceName / creditsText
  final int readyInMinutes;
  final String difficulty; // derived from readyInMinutes
  final int calories;
  final List<Ingredient> ingredients;
  final String summary; // html description from spoonacular
  final String sourceUrl;

  Recipe({
    required this.id,
    required this.title,
    required this.image,
    required this.rating,
    required this.author,
    required this.readyInMinutes,
    required this.difficulty,
    required this.calories,
    required this.ingredients,
    required this.summary,
    required this.sourceUrl,
  });

  static String _difficultyFromTime(int minutes) {
    if (minutes <= 20) return 'Easy';
    if (minutes <= 45) return 'Medium';
    return 'Hard';
  }

  static double _ratingFromScore(dynamic score) {
    final s = (score is num) ? score.toDouble() : 70.0;
    final r = (s / 20.0); // 0-100 -> 0-5
    return double.parse(r.clamp(0, 5).toStringAsFixed(1));
  }

  static int _caloriesFromNutrition(Map<String, dynamic>? nutrition) {
    if (nutrition == null) return 0;
    final nutrients = nutrition['nutrients'] as List<dynamic>?;
    if (nutrients == null) return 0;
    final cal = nutrients.firstWhere(
      (n) => n['name'] == 'Calories',
      orElse: () => {'amount': 0},
    );
    return (cal['amount'] as num?)?.round() ?? 0;
  }

  // Used for the search/listing screens (Home)
  factory Recipe.fromComplexSearchJson(Map<String, dynamic> json) {
    final minutes = json['readyInMinutes'] ?? 30;
    return Recipe(
      id: json['id'],
      title: json['title'] ?? '',
      image: json['image'] ?? '',
      rating: _ratingFromScore(json['spoonacularScore']),
      author: json['sourceName'] ?? 'Unknown Chef',
      readyInMinutes: minutes,
      difficulty: _difficultyFromTime(minutes),
      calories: _caloriesFromNutrition(json['nutrition']),
      ingredients: const [],
      summary: json['summary'] ?? '',
      sourceUrl: json['sourceUrl'] ?? '',
    );
  }

  // Used for the recipe details screen (full /information response)
  factory Recipe.fromDetailJson(Map<String, dynamic> json) {
    final minutes = json['readyInMinutes'] ?? 30;
    final rawIngredients = (json['extendedIngredients'] as List<dynamic>? ?? [])
        .map((e) => Ingredient.fromJson(e))
        .toList();
    return Recipe(
      id: json['id'],
      title: json['title'] ?? '',
      image: json['image'] ?? '',
      rating: _ratingFromScore(json['spoonacularScore']),
      author: json['sourceName'] ?? json['creditsText'] ?? 'Unknown Chef',
      readyInMinutes: minutes,
      difficulty: _difficultyFromTime(minutes),
      calories: _caloriesFromNutrition(json['nutrition']),
      ingredients: rawIngredients,
      summary: json['summary'] ?? '',
      sourceUrl: json['sourceUrl'] ?? '',
    );
  }

  // Used to rebuild a Recipe from local (saved) JSON storage
  factory Recipe.fromLocalJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'],
      title: json['title'] ?? '',
      image: json['image'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      author: json['author'] ?? '',
      readyInMinutes: json['readyInMinutes'] ?? 0,
      difficulty: json['difficulty'] ?? 'Easy',
      calories: json['calories'] ?? 0,
      ingredients: const [],
      summary: json['summary'] ?? '',
      sourceUrl: json['sourceUrl'] ?? '',
    );
  }

  Map<String, dynamic> toLocalJson({String status = 'untried'}) {
    return {
      'id': id,
      'title': title,
      'image': image,
      'rating': rating,
      'author': author,
      'readyInMinutes': readyInMinutes,
      'difficulty': difficulty,
      'calories': calories,
      'summary': summary,
      'sourceUrl': sourceUrl,
      'status': status,
    };
  }

  // Strips basic HTML tags spoonacular includes in `summary`
  String get plainSummary {
    return summary.replaceAll(RegExp(r'<[^>]*>'), '');
  }
}
