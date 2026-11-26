import 'package:material_ui/material_ui.dart';

import '../services/recipe_store.dart';
import '../widgets/message_view.dart';
import '../widgets/recipe_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({
    super.key,
    required this.store,
    required this.onExplore,
    required this.onOpenRecipe,
  });

  final RecipeStore store;
  final VoidCallback onExplore;
  final ValueChanged<int> onOpenRecipe;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Favoritos',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('Receitas salvas nesta sessão.'),
          ),
        ),
        Expanded(
          child: AnimatedBuilder(
            animation: store,
            builder: (context, _) {
              final favorites = store.favorites;
              if (favorites.isEmpty) {
                return MessageView(
                  icon: Icons.favorite_border,
                  title: 'Nenhum favorito',
                  message:
                      'Marque uma receita como favorita para encontrá-la aqui.',
                  actionLabel: 'Explorar receitas',
                  onAction: onExplore,
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final recipe = favorites[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: RecipeCard(
                      recipe: recipe,
                      store: store,
                      onTap: () => onOpenRecipe(recipe.id),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
