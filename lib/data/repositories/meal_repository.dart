import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:mmealplan/core/services/supabase_service.dart';
import 'package:mmealplan/data/models/meal_model.dart';

class MealRepository {
  final SupabaseClient _supabase = Get.find<SupabaseService>().client;

  // Create a meal
  Future<MealModel> addMeal(MealModel meal) async {
    try {
      final response = await _supabase
          .from('meals')
          .insert(meal.toJson())
          .select()
          .single();
      return MealModel.fromJson(response);
    } catch (e) {
      print('Add meal database error: $e');
      throw 'Failed to add meal. Please try again.';
    }
  }

  // Read meals for a specific date
  Future<List<MealModel>> fetchMealsForDate(String userId, DateTime date) async {
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final response = await _supabase
          .from('meals')
          .select()
          .eq('user_id', userId)
          .eq('date', dateStr)
          .order('created_at', ascending: true);
      
      final list = response as List;
      return list.map((item) => MealModel.fromJson(item)).toList();
    } catch (e) {
      print('Fetch meals for date error: $e');
      throw 'Failed to load meals for ${DateFormat('MMM dd, yyyy').format(date)}.';
    }
  }

  // Fetch all meals for statistics
  Future<List<MealModel>> fetchAllMeals(String userId) async {
    try {
      final response = await _supabase
          .from('meals')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: true);
      
      final list = response as List;
      return list.map((item) => MealModel.fromJson(item)).toList();
    } catch (e) {
      print('Fetch all meals error: $e');
      throw 'Failed to load meal history.';
    }
  }

  // Update a meal
  Future<MealModel> updateMeal(MealModel meal) async {
    if (meal.id == null) throw 'Meal ID cannot be null for updates.';
    try {
      final response = await _supabase
          .from('meals')
          .update(meal.toJson())
          .eq('id', meal.id!)
          .select()
          .single();
      return MealModel.fromJson(response);
    } catch (e) {
      print('Update meal database error: $e');
      throw 'Failed to update meal. Please try again.';
    }
  }

  // Delete a meal
  Future<void> deleteMeal(String mealId) async {
    try {
      await _supabase.from('meals').delete().eq('id', mealId);
    } catch (e) {
      print('Delete meal database error: $e');
      throw 'Failed to delete meal. Please try again.';
    }
  }

  // Search meals by query string
  Future<List<MealModel>> searchMeals(String userId, String query) async {
    try {
      if (query.trim().isEmpty) return [];
      
      final response = await _supabase
          .from('meals')
          .select()
          .eq('user_id', userId)
          .or('title.ilike.%$query%,description.ilike.%$query%')
          .order('date', ascending: false);
      
      final list = response as List;
      return list.map((item) => MealModel.fromJson(item)).toList();
    } catch (e) {
      print('Search meals error: $e');
      throw 'An error occurred while searching. Please try again.';
    }
  }
}
