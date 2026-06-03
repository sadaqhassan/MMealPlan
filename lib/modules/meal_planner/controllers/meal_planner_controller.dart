import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mmealplan/data/models/meal_model.dart';
import 'package:mmealplan/data/repositories/meal_repository.dart';
import 'package:mmealplan/modules/auth/controllers/auth_controller.dart';
import 'package:mmealplan/modules/home/controllers/home_controller.dart';
import 'package:mmealplan/modules/meal_planner/views/add_edit_meal_view.dart';

class MealPlannerController extends GetxController {
  final MealRepository _mealRepository = MealRepository();

  // Search, Loading & Error states
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isSearching = false.obs;

  // Selected date & filter states
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final RxString selectedCategory = 'All'.obs;

  // Meal list for selected date
  final RxList<MealModel> meals = <MealModel>[].obs;
  
  // Search query & list results
  final searchController = TextEditingController();
  final RxList<MealModel> searchResults = <MealModel>[].obs;

  // Add/Edit Dialog inputs
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final RxString inputMealType = 'Breakfast'.obs;
  final Rx<DateTime> inputDate = DateTime.now().obs;

  // Generate scrollable dates window (7 days before, 14 days after today)
  List<DateTime> get calendarDates {
    final today = DateTime.now();
    return List.generate(22, (index) => today.subtract(const Duration(days: 7)).add(Duration(days: index)));
  }

  @override
  void onInit() {
    super.onInit();
    fetchMeals();
    // Re-fetch when date changes
    ever(selectedDate, (_) => fetchMeals());
    // Re-fetch when category filter changes
    ever(selectedCategory, (_) => fetchMeals());
  }

  @override
  void onClose() {
    searchController.dispose();
    titleController.dispose();
    descriptionController.dispose();
    super.onClose();
  }

  // Fetch meals from repository
  Future<void> fetchMeals() async {
    if (isSearching.value) return; // Do not fetch daily if searching

    final authController = Get.find<AuthController>();
    final userId = authController.userProfile.value?.id ?? authController.currentUser?.id;

    if (userId == null) {
      errorMessage.value = 'Session expired. Please sign in again.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';

    try {
      final dateMeals = await _mealRepository.fetchMealsForDate(userId, selectedDate.value);
      
      // Apply client-side category filter
      if (selectedCategory.value == 'All') {
        meals.assignAll(dateMeals);
      } else {
        meals.assignAll(dateMeals.where((m) => m.mealType == selectedCategory.value).toList());
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Set active category filter
  void selectCategory(String category) {
    selectedCategory.value = category;
  }

  // Set active planner date
  void selectDate(DateTime date) {
    selectedDate.value = date;
  }

  // Trigger search execution
  Future<void> performSearch(String query) async {
    if (query.trim().isEmpty) {
      searchResults.clear();
      isSearching.value = false;
      fetchMeals();
      return;
    }

    final authController = Get.find<AuthController>();
    final userId = authController.userProfile.value?.id ?? authController.currentUser?.id;
    if (userId == null) return;

    isSearching.value = true;
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final results = await _mealRepository.searchMeals(userId, query);
      searchResults.assignAll(results);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Toggle search view state
  void toggleSearchMode(bool enabled) {
    isSearching.value = enabled;
    if (!enabled) {
      searchController.clear();
      searchResults.clear();
      fetchMeals();
    }
  }

  // Clear inputs before opening add dialog
  void openAddMealDialog() {
    titleController.clear();
    descriptionController.clear();
    inputMealType.value = 'Breakfast';
    inputDate.value = selectedDate.value;
    _showAddEditBottomSheet(isEdit: false);
  }

  // Open edit meal sheet
  void openEditMealDialog(MealModel meal) {
    titleController.text = meal.title;
    descriptionController.text = meal.description ?? '';
    inputMealType.value = meal.mealType;
    inputDate.value = meal.date;
    _showAddEditBottomSheet(isEdit: true, mealId: meal.id);
  }

  // Save meal (Insert / Update)
  Future<void> saveMeal({required bool isEdit, String? mealId}) async {
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    final type = inputMealType.value;
    final date = inputDate.value;

    if (title.isEmpty) {
      Get.snackbar('Input Error', 'Please enter a meal title.',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade800, colorText: Colors.white);
      return;
    }

    final authController = Get.find<AuthController>();
    final userId = authController.userProfile.value?.id ?? authController.currentUser?.id;
    if (userId == null) return;

    isLoading.value = true;
    Get.back(); // Dismiss bottom sheet

    try {
      if (isEdit) {
        final meal = MealModel(
          id: mealId,
          userId: userId,
          title: title,
          description: description.isNotEmpty ? description : null,
          mealType: type,
          date: date,
        );
        await _mealRepository.updateMeal(meal);
        Get.snackbar('Success', 'Meal updated successfully.');
      } else {
        final meal = MealModel(
          userId: userId,
          title: title,
          description: description.isNotEmpty ? description : null,
          mealType: type,
          date: date,
        );
        await _mealRepository.addMeal(meal);
        Get.snackbar('Success', 'Meal added successfully.');
      }
      
      // Refresh list & statistics dashboards
      fetchMeals();
      Get.find<HomeController>().fetchDashboardData();
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade800, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  // Confirm delete meal action
  void confirmDeleteMeal(String mealId) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete Meal'),
        content: const Text('Are you sure you want to remove this meal from your planner?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              isLoading.value = true;
              try {
                await _mealRepository.deleteMeal(mealId);
                Get.snackbar('Success', 'Meal deleted successfully.');
                fetchMeals();
                Get.find<HomeController>().fetchDashboardData();
              } catch (e) {
                Get.snackbar('Error', e.toString(),
                    snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.red.shade800, colorText: Colors.white);
              } finally {
                isLoading.value = false;
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // Bottom Sheet for adding and editing meals
  void _showAddEditBottomSheet({required bool isEdit, String? mealId}) {
    Get.bottomSheet(
      AddEditMealSheet(isEdit: isEdit, mealId: mealId),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
