import 'package:material_ui/material_ui.dart';

import '../services/recipe_api.dart';
import '../services/recipe_store.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'recipe_detail_screen.dart';
import 'recipe_search_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, required this.api});

  final RecipeApi api;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final RecipeStore _store = RecipeStore();
  int _selectedIndex = 0;

  void _openSearch(String query) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RecipeSearchScreen(
          api: widget.api,
          store: _store,
          initialQuery: query,
          onOpenRecipe: _openRecipe,
        ),
      ),
    );
  }

  void _openRecipe(int id) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            RecipeDetailScreen(api: widget.api, store: _store, recipeId: id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Saborê',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          ExploreScreen(
            api: widget.api,
            store: _store,
            onSearch: _openSearch,
            onOpenRecipe: _openRecipe,
          ),
          FavoritesScreen(
            store: _store,
            onExplore: () => setState(() => _selectedIndex = 0),
            onOpenRecipe: _openRecipe,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explorar',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
    );
  }
}
