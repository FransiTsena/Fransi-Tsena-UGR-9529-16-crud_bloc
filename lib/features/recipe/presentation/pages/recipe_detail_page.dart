import 'package:flutter/material.dart';
import '../../data/models/recipe.dart';
import '../bloc/recipe_bloc.dart';

class RecipeViewPage extends StatelessWidget {
  final int recipeId;
  final RecipeBloc bloc;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const RecipeViewPage({
    super.key,
    required this.recipeId,
    required this.bloc,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return StreamBuilder<RecipeState>(
      stream: bloc.stream,
      initialData: bloc.state,
      builder: (context, snapshot) {
        final state = snapshot.data;
        Recipe? recipe;
        if (state is RecipeLoaded) {
          final index = state.recipes.indexWhere((r) => r.id == recipeId);
          if (index != -1) {
            recipe = state.recipes[index];
          }
        }
        if (recipe == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text(recipe.name),
            foregroundColor: primaryColor,
            actions: [
              if (onEdit != null)
                IconButton(
                  icon: Icon(Icons.edit_outlined, color: primaryColor),
                  onPressed: onEdit,
                ),
              if (onDelete != null)
                IconButton(
                  icon: Icon(Icons.delete_outline, color: primaryColor.withValues(alpha: 0.9)),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text('Delete Recipe', style: TextStyle(color: primaryColor)),
                        content: Text('Are you sure you want to delete ${recipe!.name}?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text('Cancel', style: TextStyle(color: primaryColor.withValues(alpha: 0.6))),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Delete', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true && context.mounted) {
                      onDelete?.call();
                      Navigator.pop(context);
                    }
                  },
                ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (recipe.image.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        recipe.image,
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 250,
                          color: Colors.grey[300],
                          child: Icon(Icons.broken_image, size: 100, color: primaryColor.withValues(alpha: 0.5)),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(recipe.name, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: primaryColor)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Chip(label: Text(recipe.difficulty), backgroundColor: primaryColor.withValues(alpha: 0.1)),
                          const SizedBox(width: 8),
                          Chip(label: Text(recipe.cuisine), backgroundColor: primaryColor.withValues(alpha: 0.1)),
                          const SizedBox(width: 8),
                          Icon(Icons.star, color: primaryColor, size: 20),
                          Text(' ${recipe.rating} (${recipe.reviewCount})', style: TextStyle(color: primaryColor)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text('Ingredients', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: primaryColor, fontWeight: FontWeight.bold)),
                      Divider(color: primaryColor.withValues(alpha: 0.3)),
                      ...recipe.ingredients.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
                            Expanded(child: Text(item)),
                          ],
                        ),
                      )),
                      const SizedBox(height: 24),
                      Text('Instructions', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: primaryColor, fontWeight: FontWeight.bold)),
                      Divider(color: primaryColor.withValues(alpha: 0.3)),
                      ...recipe.instructions.asMap().entries.map((entry) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${entry.key + 1}. ', style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
                            Expanded(child: Text(entry.value)),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
