import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:receitas_tops/app.dart';
import 'package:receitas_tops/models/recipe.dart';
import 'package:receitas_tops/services/recipe_api.dart';

void main() {
  final recipe = Recipe(
    id: 1,
    name: 'Classic Margherita Pizza',
    ingredients: const ['Pizza dough', 'Tomato sauce'],
    instructions: const ['Preheat the oven.', 'Bake the pizza.'],
    prepTimeMinutes: 20,
    cookTimeMinutes: 15,
    servings: 4,
    rating: 4.6,
    difficulty: 'Easy',
    cuisine: 'Italian',
    mealTypes: const ['Dinner'],
  );

  testWidgets('exibe receitas e abre os detalhes com a opção de favorito', (
    tester,
  ) async {
    await tester.pumpWidget(SaboreApp(api: FakeRecipeApi([recipe])));
    await tester.pumpAndSettle();

    expect(find.text('Saborê'), findsOneWidget);
    expect(find.text('Receitas disponíveis'), findsOneWidget);
    expect(find.text(recipe.name), findsOneWidget);

    await tester.tap(find.text(recipe.name));
    await tester.pumpAndSettle();

    expect(find.text('Ingredientes'), findsOneWidget);
    expect(find.text('Pizza dough'), findsOneWidget);
    expect(find.text('Modo de preparo'), findsOneWidget);
    expect(find.text('Salvar nos favoritos'), findsOneWidget);
  });

  testWidgets('salva e remove receitas dos favoritos', (tester) async {
    await tester.pumpWidget(SaboreApp(api: FakeRecipeApi([recipe])));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Adicionar aos favoritos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Favoritos'));
    await tester.pumpAndSettle();

    expect(find.text('Receitas salvas nesta sessão.'), findsOneWidget);
    expect(find.text(recipe.name), findsOneWidget);

    await tester.tap(find.byTooltip('Remover dos favoritos'));
    await tester.pumpAndSettle();

    expect(find.text('Nenhum favorito'), findsOneWidget);
  });

  testWidgets('não abre a busca para uma consulta vazia', (tester) async {
    await tester.pumpWidget(SaboreApp(api: FakeRecipeApi([recipe])));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buscar receitas'));
    await tester.pumpAndSettle();

    expect(find.text('Digite um nome para pesquisar.'), findsOneWidget);
    expect(find.text('Pesquisar receitas'), findsNothing);
  });

  testWidgets('pesquisa pelo nome e permite limpar os resultados', (
    tester,
  ) async {
    final api = FakeRecipeApi([recipe]);
    await tester.pumpWidget(SaboreApp(api: api));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('campo-busca-home')),
      '  Pizza  ',
    );
    await tester.tap(find.text('Buscar receitas'));
    await tester.pumpAndSettle();

    expect(api.searchedQueries, ['Pizza']);
    expect(find.text('Resultados para “Pizza”'), findsOneWidget);
    expect(find.text(recipe.name), findsOneWidget);

    await tester.tap(find.text('Limpar pesquisa'));
    await tester.pumpAndSettle();

    expect(find.text('Qual receita você procura?'), findsOneWidget);
    expect(find.text('Resultados para “Pizza”'), findsNothing);
  });

  test('lê os campos opcionais e preserva valores ausentes', () {
    final parsed = Recipe.fromJson({
      'id': 7,
      'name': '  Receita de teste  ',
      'ingredients': ['Um item', 12],
      'instructions': ['Primeiro passo'],
      'prepTimeMinutes': 10,
      'rating': '4.5',
      'mealType': ['Lunch'],
    });

    expect(parsed.name, 'Receita de teste');
    expect(parsed.ingredients, ['Um item']);
    expect(parsed.totalTimeMinutes, isNull);
    expect(parsed.timeLabel, 'Preparo 10 min');
    expect(parsed.cookTimeMinutes, isNull);
    expect(parsed.servings, isNull);
    expect(parsed.rating, 4.5);
    expect(parsed.mealTypes, ['Lunch']);
  });
}

class FakeRecipeApi extends RecipeApi {
  FakeRecipeApi(this.recipes);

  final List<Recipe> recipes;
  final List<String> searchedQueries = [];

  @override
  Future<List<Recipe>> getRecipes() async => recipes;

  @override
  Future<List<Recipe>> searchRecipes(String query) async {
    searchedQueries.add(query);
    final normalizedQuery = query.toLowerCase();
    return recipes
        .where((recipe) => recipe.name.toLowerCase().contains(normalizedQuery))
        .toList();
  }

  @override
  Future<Recipe> getRecipe(int id) async =>
      recipes.singleWhere((recipe) => recipe.id == id);
}
