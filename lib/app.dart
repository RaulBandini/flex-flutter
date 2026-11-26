import 'package:material_ui/material_ui.dart';

import 'services/recipe_api.dart';
import 'screens/main_screen.dart';

class SaboreApp extends StatelessWidget {
  const SaboreApp({super.key, this.api});

  final RecipeApi? api;

  @override
  Widget build(BuildContext context) {
    const verdeEscuro = Color(0xFF315C45);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Saborê',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: verdeEscuro,
          surface: const Color(0xFFFFFBF5),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFFBF5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFFFBF5),
          foregroundColor: Color(0xFF26352B),
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: MainScreen(api: api ?? RecipeApi()),
    );
  }
}
