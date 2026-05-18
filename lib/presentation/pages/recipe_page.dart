import 'package:flutter/material.dart';
import '../../blocs/recipe_bloc.dart';
import '../widgets/recipe_card.dart';
import 'recipe_create_page.dart';
import 'recipe_detail_page.dart';

class RecipePage extends StatelessWidget {
  final RecipeBloc bloc;
  const RecipePage({super.key, required this.bloc});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Recipes CRUD with BLoC', style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.grey[50],
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: primaryColor),
            onPressed: () => bloc.fetchRecipes(),
          ),
        ],
      ),
      body: StreamBuilder<RecipeState>(
        stream: bloc.stream,
        initialData: bloc.state,
        builder: (context, snapshot) {
          final state = snapshot.data;
          if (state is RecipeLoading) {
            return Center(child: CircularProgressIndicator(color: primaryColor));
          } else if (state is RecipeLoaded) {
            if (state.recipes.isEmpty) {
              return Center(child: Text('No recipes found', style: TextStyle(color: primaryColor)));
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: state.recipes.length,
              itemBuilder: (context, index) {
                final recipe = state.recipes[index];
                return RecipeCard(
                  recipe: recipe,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RecipeViewPage(
                          recipeId: recipe.id!,
                          bloc: bloc,
                          onEdit: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RecipeDetailPage(
                                  recipe: recipe,
                                  onSave: (updatedRecipe) => bloc.updateRecipe(updatedRecipe),
                                ),
                              ),
                            );
                          },
                          onDelete: () {
                            bloc.deleteRecipe(recipe.id!);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            );
          } else if (state is RecipeError) {
            return Center(child: Text('Error: ${state.message}', style: const TextStyle(color: Colors.red)));
          } else {
            return Center(child: Text('Press refresh to load recipes', style: TextStyle(color: primaryColor)));
          }
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RecipeDetailPage(
                onSave: (newRecipe) => bloc.addRecipe(newRecipe),
              ),
            ),
          );
        },
        label: const Text('Add Recipe'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
