import 'package:bloc/bloc.dart';
import '../models/recipe.dart';
import '../repositories/recipe_repository.dart';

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

abstract class RecipeState {}
class RecipeInitial extends RecipeState {}
class RecipeLoading extends RecipeState {}
class RecipeLoaded extends RecipeState {
  final List<Recipe> recipes;
  RecipeLoaded(this.recipes);
}
class RecipeError extends RecipeState {
  final String message;
  RecipeError(this.message);
}

class RecipeBloc extends Bloc<RecipeEvent, RecipeState> {
  final RecipeRepository _repository;

  RecipeBloc(this._repository) : super(RecipeInitial()) {
    on<RecipeRequested>(_onRequested);
    on<RecipeAdded>(_onAdded);
    on<RecipeUpdated>(_onUpdated);
    on<RecipeDeleted>(_onDeleted);
  }

  void fetchRecipes() => add(RecipeRequested());
  void addRecipe(Recipe recipe) => add(RecipeAdded(recipe));
  void updateRecipe(Recipe recipe) => add(RecipeUpdated(recipe));
  void deleteRecipe(int id) => add(RecipeDeleted(id));

  Future<void> _onRequested(RecipeRequested event, Emitter<RecipeState> emit) async {
    emit(RecipeLoading());
    try {
      final recipes = await _repository.getRecipes();
      emit(RecipeLoaded(recipes));
    } catch (e) {
      emit(RecipeError(e.toString()));
    }
  }

  Future<void> _onAdded(RecipeAdded event, Emitter<RecipeState> emit) async {
    try {
      final newRecipe = await _repository.createRecipe(event.recipe);
      final currentRecipes = state is RecipeLoaded ? List<Recipe>.from((state as RecipeLoaded).recipes) : <Recipe>[];
      final bool idExists = currentRecipes.any((r) => r.id == newRecipe.id);
      final recipeToAdd = idExists ? Recipe(
            id: DateTime.now().millisecondsSinceEpoch,
            name: newRecipe.name,
            cuisine: newRecipe.cuisine,
            difficulty: newRecipe.difficulty,
            ingredients: newRecipe.ingredients,
            instructions: newRecipe.instructions,
            prepTimeMinutes: newRecipe.prepTimeMinutes,
            cookTimeMinutes: newRecipe.cookTimeMinutes,
            servings: newRecipe.servings,
            caloriesPerServing: newRecipe.caloriesPerServing,
            tags: newRecipe.tags,
            userId: newRecipe.userId,
            image: newRecipe.image.isEmpty ? 'https://dummyjson.com/recipe-image/1.jpg' : newRecipe.image,
            rating: newRecipe.rating,
            reviewCount: newRecipe.reviewCount,
            mealType: newRecipe.mealType,
          ) : newRecipe;
      currentRecipes.insert(0, recipeToAdd);
      emit(RecipeLoaded(currentRecipes));
    } catch (e) {
      emit(RecipeError(e.toString()));
    }
  }

  Future<void> _onUpdated(RecipeUpdated event, Emitter<RecipeState> emit) async {
    try {
      final updatedRecipe = await _repository.updateRecipe(event.recipe);
      if (state is RecipeLoaded) {
        final currentRecipes = (state as RecipeLoaded).recipes.map((r) => r.id == updatedRecipe.id ? updatedRecipe : r).toList();
        emit(RecipeLoaded(currentRecipes));
      }
    } catch (e) {
      if (e.toString().contains('404') && state is RecipeLoaded) {
        final currentRecipes = (state as RecipeLoaded).recipes.map((r) => r.id == event.recipe.id ? event.recipe : r).toList();
        emit(RecipeLoaded(currentRecipes));
      } else {
        emit(RecipeError(e.toString()));
      }
    }
  }

  Future<void> _onDeleted(RecipeDeleted event, Emitter<RecipeState> emit) async {
    try {
      await _repository.deleteRecipe(event.id);
      if (state is RecipeLoaded) {
        final currentRecipes = (state as RecipeLoaded).recipes.where((r) => r.id != event.id).toList();
        emit(RecipeLoaded(currentRecipes));
      }
    } catch (e) {
      if (e.toString().contains('404') && state is RecipeLoaded) {
        final currentRecipes = (state as RecipeLoaded).recipes.where((r) => r.id != event.id).toList();
        emit(RecipeLoaded(currentRecipes));
      } else {
        emit(RecipeError(e.toString()));
      }
    }
  }
}
