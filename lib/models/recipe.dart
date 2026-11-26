class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.instructions,
    this.imageUrl,
    this.prepTimeMinutes,
    this.cookTimeMinutes,
    this.servings,
    this.rating,
    this.difficulty,
    this.cuisine,
    this.mealTypes = const [],
  });

  final int id;
  final String name;
  final List<String> ingredients;
  final List<String> instructions;
  final String? imageUrl;
  final int? prepTimeMinutes;
  final int? cookTimeMinutes;
  final int? servings;
  final num? rating;
  final String? difficulty;
  final String? cuisine;
  final List<String> mealTypes;

  int? get totalTimeMinutes {
    if (prepTimeMinutes == null || cookTimeMinutes == null) {
      return null;
    }
    return prepTimeMinutes! + cookTimeMinutes!;
  }

  String get timeLabel {
    final total = totalTimeMinutes;
    if (total != null) {
      return '$total min';
    }
    if (prepTimeMinutes != null) {
      return 'Preparo ${prepTimeMinutes!} min';
    }
    if (cookTimeMinutes != null) {
      return 'Cozimento ${cookTimeMinutes!} min';
    }
    return 'Tempo indisponível';
  }

  factory Recipe.fromJson(Map<String, Object?> json) {
    final id = _integer(json['id']);
    if (id == null) {
      throw const FormatException('Receita sem identificador válido.');
    }

    final name = _text(json['name']);
    final image = _text(json['image']);

    return Recipe(
      id: id,
      name: name.isEmpty ? 'Receita sem nome' : name,
      ingredients: _stringList(json['ingredients']),
      instructions: _stringList(json['instructions']),
      imageUrl: image.isEmpty ? null : image,
      prepTimeMinutes: _integer(json['prepTimeMinutes']),
      cookTimeMinutes: _integer(json['cookTimeMinutes']),
      servings: _integer(json['servings']),
      rating: _number(json['rating']),
      difficulty: _optionalText(json['difficulty']),
      cuisine: _optionalText(json['cuisine']),
      mealTypes: _stringList(json['mealType']),
    );
  }

  static String _text(Object? value) => value is String ? value.trim() : '';

  static String? _optionalText(Object? value) {
    final text = _text(value);
    return text.isEmpty ? null : text;
  }

  static int? _integer(Object? value) {
    if (value is num) {
      return value.toInt();
    }
    return value is String ? int.tryParse(value) : null;
  }

  static num? _number(Object? value) {
    if (value is num) {
      return value;
    }
    return value is String ? num.tryParse(value) : null;
  }

  static List<String> _stringList(Object? value) {
    if (value is! List) {
      return const [];
    }
    return value.whereType<String>().toList();
  }
}
