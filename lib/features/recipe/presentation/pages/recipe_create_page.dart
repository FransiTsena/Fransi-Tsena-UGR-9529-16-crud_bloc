import 'package:flutter/material.dart';
import '../../data/models/recipe.dart';

class RecipeDetailPage extends StatefulWidget {
  final Recipe? recipe;
  final Function(Recipe) onSave;
  const RecipeDetailPage({super.key, this.recipe, required this.onSave});
  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _cuisineController;
  late TextEditingController _difficultyController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.recipe?.name ?? '');
    _cuisineController = TextEditingController(text: widget.recipe?.cuisine ?? '');
    _difficultyController = TextEditingController(text: widget.recipe?.difficulty ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cuisineController.dispose();
    _difficultyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return Scaffold(
      appBar: AppBar(title: Text(widget.recipe == null ? 'Add Recipe' : 'Edit Recipe'), foregroundColor: primaryColor),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Name', labelStyle: TextStyle(color: primaryColor), border: const OutlineInputBorder(), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: primaryColor, width: 2))),
                validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _cuisineController,
                decoration: InputDecoration(labelText: 'Cuisine', labelStyle: TextStyle(color: primaryColor), border: const OutlineInputBorder(), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: primaryColor, width: 2))),
                validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _difficultyController,
                decoration: InputDecoration(labelText: 'Difficulty', labelStyle: TextStyle(color: primaryColor), border: const OutlineInputBorder(), focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: primaryColor, width: 2))),
                validator: (value) => (value == null || value.isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveRecipe,
        label: const Text('Save Recipe', style: TextStyle(fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.save),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
    );
  }

  void _saveRecipe() {
    if (_formKey.currentState!.validate()) {
      final recipe = Recipe(
        id: widget.recipe?.id,
        name: _nameController.text,
        cuisine: _cuisineController.text,
        difficulty: _difficultyController.text,
        ingredients: widget.recipe?.ingredients ?? [],
        instructions: widget.recipe?.instructions ?? [],
        prepTimeMinutes: widget.recipe?.prepTimeMinutes ?? 0,
        cookTimeMinutes: widget.recipe?.cookTimeMinutes ?? 0,
        servings: widget.recipe?.servings ?? 0,
        caloriesPerServing: widget.recipe?.caloriesPerServing ?? 0,
        tags: widget.recipe?.tags ?? [],
        userId: widget.recipe?.userId ?? 0,
        image: widget.recipe?.image ?? '',
        rating: widget.recipe?.rating ?? 0.0,
        reviewCount: widget.recipe?.reviewCount ?? 0,
        mealType: widget.recipe?.mealType ?? [],
      );
      widget.onSave(recipe);
      Navigator.pop(context);
    }
  }
}
