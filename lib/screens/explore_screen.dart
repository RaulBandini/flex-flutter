import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../services/recipe_api.dart';
import '../services/recipe_store.dart';
import '../widgets/message_view.dart';
import '../widgets/recipe_card.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.api,
    required this.store,
    required this.onSearch,
    required this.onOpenRecipe,
  });

  final RecipeApi api;
  final RecipeStore store;
  final ValueChanged<String> onSearch;
  final ValueChanged<int> onOpenRecipe;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Recipe> _recipes = const [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _searchError;

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRecipes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final recipes = await widget.api.getRecipes();
      if (!mounted) return;
      setState(() {
        _recipes = recipes;
        _isLoading = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Verifique sua conexão e tente novamente.';
      });
    }
  }

  void _search() {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() => _searchError = 'Digite um nome para pesquisar.');
      return;
    }
    setState(() => _searchError = null);
    widget.onSearch(query);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Receitas',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text('Pesquise uma receita pelo nome.'),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('campo-busca-home'),
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _search(),
                onChanged: (_) {
                  if (_searchError != null) {
                    setState(() => _searchError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Nome da receita',
                  hintText: 'Buscar pelo nome',
                  prefixIcon: const Icon(Icons.search),
                  errorText: _searchError,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _search,
                  icon: const Icon(Icons.search),
                  label: const Text('Buscar receitas'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF315C45),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Receitas disponíveis',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Expanded(child: _buildRecipeList()),
      ],
    );
  }

  Widget _buildRecipeList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return MessageView(
        icon: Icons.wifi_off,
        title: 'Não foi possível carregar as receitas.',
        message: _errorMessage!,
        actionLabel: 'Tentar novamente',
        onAction: _loadRecipes,
      );
    }
    if (_recipes.isEmpty) {
      return const MessageView(
        icon: Icons.menu_book_outlined,
        title: 'Nenhuma receita disponível',
        message: 'Tente carregar as receitas novamente mais tarde.',
      );
    }
    return RefreshIndicator(
      onRefresh: _loadRecipes,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        itemCount: _recipes.length,
        itemBuilder: (context, index) {
          final recipe = _recipes[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: RecipeCard(
              recipe: recipe,
              store: widget.store,
              onTap: () => widget.onOpenRecipe(recipe.id),
            ),
          );
        },
      ),
    );
  }
}
