import 'package:material_ui/material_ui.dart';

import '../models/recipe.dart';
import '../services/recipe_store.dart';
import 'recipe_image.dart';

class RecipeCard extends StatelessWidget {
  const RecipeCard({
    super.key,
    required this.recipe,
    required this.store,
    required this.onTap,
  });

  final Recipe recipe;
  final RecipeStore store;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final details = [
      recipe.difficulty,
      recipe.cuisine,
    ].whereType<String>().join(' · ');

    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFF0EEE8)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              RecipeImage(imageUrl: recipe.imageUrl, width: 92, height: 92),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      details.isEmpty
                          ? recipe.timeLabel
                          : '${recipe.timeLabel} · $details',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF777D75),
                        fontSize: 12,
                      ),
                    ),
                    if (recipe.rating != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: Color(0xFFD49728),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text('${recipe.rating!.toStringAsFixed(1)} / 5'),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              AnimatedBuilder(
                animation: store,
                builder: (context, _) {
                  final isFavorite = store.isFavorite(recipe.id);
                  return IconButton(
                    tooltip: isFavorite
                        ? 'Remover dos favoritos'
                        : 'Adicionar aos favoritos',
                    onPressed: () => store.toggleFavorite(recipe),
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: const Color(0xFF315C45),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
