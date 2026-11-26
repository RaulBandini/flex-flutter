import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../services/recipe_api.dart';
import '../services/recipe_store.dart';
import '../widgets/message_view.dart';
import '../widgets/recipe_card.dart';

class RecipeSearchScreen extends StatefulWidget {
  const RecipeSearchScreen({
    super.key,
    required this.api,
    required this.store,
    required this.initialQuery,
    required this.onOpenRecipe,
  });

  final RecipeApi api;
  final RecipeStore store;
  final String initialQuery;
  final ValueChanged<int> onOpenRecipe;

  @override
  State<RecipeSearchScreen> createState() => _RecipeSearchScreenState();
}

class _RecipeSearchScreenState extends State<RecipeSearchScreen> {
  late final TextEditingController _searchController;
  List<Recipe>? _recipes;
  bool _isLoading = false;
  String? _searchedTerm;
  String? _errorMessage;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    if (widget.initialQuery.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _search());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_isLoading) return;
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _validationError = 'Digite um nome para pesquisar.';
        _searchedTerm = null;
        _recipes = null;
        _errorMessage = null;
      });
      return;
    }

    setState(() {
      _validationError = null;
      _searchedTerm = query;
      _recipes = null;
      _errorMessage = null;
      _isLoading = true;
    });
    try {
      final recipes = await widget.api.searchRecipes(query);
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

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _recipes = null;
      _searchedTerm = null;
      _errorMessage = null;
      _validationError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pesquisar receitas')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              onChanged: (_) {
                if (_validationError != null) {
                  setState(() => _validationError = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Nome da receita',
                hintText: 'Ex.: Margherita',
                errorText: _validationError,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isLoading ? null : _search,
                child: const Text('Pesquisar'),
              ),
            ),
            if (_searchedTerm != null)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Resultados para “$_searchedTerm”',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            Expanded(child: _buildResults()),
            if (_searchedTerm != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _isLoading ? null : _clearSearch,
                  child: const Text('Limpar pesquisa'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_errorMessage != null) {
      return MessageView(
        icon: Icons.wifi_off,
        title: 'Não foi possível carregar as receitas.',
        message: _errorMessage!,
        actionLabel: 'Tentar novamente',
        onAction: _search,
      );
    }
    final recipes = _recipes;
    if (recipes == null) {
      return const MessageView(
        icon: Icons.search,
        title: 'Qual receita você procura?',
        message: 'Você pode buscar por parte do nome da receita.',
      );
    }
    if (recipes.isEmpty) {
      return MessageView(
        icon: Icons.search_off,
        title: 'Nenhum resultado',
        message: 'Não encontramos receitas para esse nome. Tente outro termo.',
        actionLabel: 'Ver todas as receitas',
        onAction: () => Navigator.of(context).pop(),
        secondaryActionLabel: 'Alterar pesquisa',
        onSecondaryAction: _clearSearch,
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 12),
      itemCount: recipes.length,
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: RecipeCard(
            recipe: recipe,
            store: widget.store,
            onTap: () => widget.onOpenRecipe(recipe.id),
          ),
        );
      },
    );
  }
}
