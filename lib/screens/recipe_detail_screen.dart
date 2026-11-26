import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../services/recipe_api.dart';
import '../services/recipe_store.dart';
import '../widgets/message_view.dart';
import '../widgets/recipe_image.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.api,
    required this.store,
    required this.recipeId,
  });

  final RecipeApi api;
  final RecipeStore store;
  final int recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  Recipe? _recipe;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRecipe();
  }

  Future<void> _loadRecipe() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final recipe = await widget.api.getRecipe(widget.recipeId);
      if (!mounted) return;
      setState(() {
        _recipe = recipe;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Receita')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? MessageView(
              icon: Icons.wifi_off,
              title: 'Não foi possível carregar a receita.',
              message: _errorMessage!,
              actionLabel: 'Tentar novamente',
              onAction: _loadRecipe,
            )
          : _recipe == null
          ? const MessageView(
              icon: Icons.menu_book_outlined,
              title: 'Receita não encontrada',
              message: 'Volte à lista e escolha outra receita.',
            )
          : _buildRecipe(_recipe!),
    );
  }

  Widget _buildRecipe(Recipe recipe) {
    final categories = [
      recipe.cuisine,
      recipe.difficulty,
      ...recipe.mealTypes,
    ].whereType<String>().toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RecipeImage(
            imageUrl: recipe.imageUrl,
            width: double.infinity,
            height: 210,
          ),
          const SizedBox(height: 18),
          Text(
            recipe.name,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          if (categories.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              categories.join(' · '),
              style: const TextStyle(color: Color(0xFF777D75)),
            ),
          ],
          if (recipe.rating != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.star, color: Color(0xFFD49728), size: 18),
                const SizedBox(width: 4),
                Text('${recipe.rating!.toStringAsFixed(1)} / 5'),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _InfoBadge(icon: Icons.schedule, text: recipe.timeLabel),
              if (recipe.servings != null)
                _InfoBadge(
                  icon: Icons.people_outline,
                  text: '${recipe.servings} porções',
                ),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: widget.store,
            builder: (context, _) {
              final isFavorite = widget.store.isFavorite(recipe.id);
              return OutlinedButton.icon(
                onPressed: () => widget.store.toggleFavorite(recipe),
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
                label: Text(
                  isFavorite ? 'Remover dos favoritos' : 'Salvar nos favoritos',
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          const Text(
            'Ingredientes',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (recipe.ingredients.isEmpty)
            const Text('Ingredientes não informados.')
          else
            ...recipe.ingredients.map(
              (ingredient) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(child: Text(ingredient)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 22),
          const Text(
            'Modo de preparo',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (recipe.instructions.isEmpty)
            const Text('Instruções não informadas.')
          else
            ...recipe.instructions.indexed.map(
              (entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${entry.$1 + 1}.',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(entry.$2)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFE9F0E7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: const Color(0xFF315C45)),
            const SizedBox(width: 6),
            Text(text),
          ],
        ),
      ),
    );
  }
}
