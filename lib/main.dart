import 'package:flutter/material.dart';
import 'features/recipe/presentation/bloc/recipe_bloc.dart';
import 'features/recipe/data/repositories/recipe_repository.dart';
import 'features/recipe/presentation/pages/recipe_page.dart';

void main() {
  final repository = RecipeRepository();
  final bloc = RecipeBloc(repository);

  runApp(MyApp(bloc: bloc));

  // Initial fetch
  bloc.fetchRecipes();
}

class MyApp extends StatelessWidget {
  final RecipeBloc bloc;

  const MyApp({super.key, required this.bloc});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe CRUD with BLoC',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 151, 69, 25),
        ),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: RecipePage(bloc: bloc),
    );
  }
}
