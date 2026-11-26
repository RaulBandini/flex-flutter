import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  final Map<int, Recipe> _favorites = {};

  List<Recipe> get favorites => List.unmodifiable(_favorites.values);

  bool isFavorite(int id) => _favorites.containsKey(id);

  void toggleFavorite(Recipe recipe) {
    if (_favorites.containsKey(recipe.id)) {
      _favorites.remove(recipe.id);
    } else {
      _favorites[recipe.id] = recipe;
    }
    notifyListeners();
  }
}
