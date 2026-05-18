import 'package:dio/dio.dart';
import '../models/recipe.dart';

class RecipeRepository {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'https://dummyjson.com'));

  Future<List<Recipe>> getRecipes() async {
    try {
      final response = await _dio.get('/recipes');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['recipes'];
        return data.map((json) => Recipe.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load recipes');
      }
    } catch (e) {
      throw Exception('Error fetching recipes: $e');
    }
  }

  Future<Recipe> createRecipe(Recipe recipe) async {
    try {
      final response = await _dio.post('/recipes/add', data: recipe.toJson());
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Recipe.fromJson(response.data);
      } else {
        throw Exception('Failed to create recipe');
      }
    } catch (e) {
      throw Exception('Error creating recipe: $e');
    }
  }

  Future<Recipe> updateRecipe(Recipe recipe) async {
    try {
      final response = await _dio.put('/recipes/${recipe.id}', data: recipe.toJson());
      if (response.statusCode == 200) {
        return Recipe.fromJson(response.data);
      } else {
        throw Exception('Failed to update recipe');
      }
    } catch (e) {
      throw Exception('Error updating recipe: $e');
    }
  }

  Future<void> deleteRecipe(int id) async {
    try {
      final response = await _dio.delete('/recipes/$id');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete recipe');
      }
    } catch (e) {
      throw Exception('Error deleting recipe: $e');
    }
  }
}
