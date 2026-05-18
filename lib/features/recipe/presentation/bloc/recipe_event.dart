import '../../data/models/recipe.dart';

abstract class RecipeEvent {}

class RecipeRequested extends RecipeEvent {}

class RecipeAdded extends RecipeEvent {
  final Recipe recipe;
  RecipeAdded(this.recipe);
}

class RecipeUpdated extends RecipeEvent {
  final Recipe recipe;
  RecipeUpdated(this.recipe);
}

class RecipeDeleted extends RecipeEvent {
  final int id;
  RecipeDeleted(this.id);
}
