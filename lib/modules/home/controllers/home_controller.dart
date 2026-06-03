import 'package:get/get.dart';
import 'package:mmealplan/data/models/meal_model.dart';
import 'package:mmealplan/data/repositories/meal_repository.dart';
import 'package:mmealplan/modules/auth/controllers/auth_controller.dart';

class HomeController extends GetxController {
  final MealRepository _mealRepository = MealRepository();

  // Selected bottom navigation index
  final RxInt selectedIndex = 0.obs;

  // Loading states
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Today's Meals list
  final RxList<MealModel> todayMeals = <MealModel>[].obs;

  // Stats Counters
  final RxInt totalMealsCount = 0.obs;
  final RxInt breakfastCount = 0.obs;
  final RxInt lunchCount = 0.obs;
  final RxInt dinnerCount = 0.obs;
  final RxInt snackCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboardData();
  }

  // Set the bottom navigation active index
  void changeTabIndex(int index) {
    selectedIndex.value = index;
    if (index == 0) {
      // Re-fetch when user navigates back to Home tab
      fetchDashboardData();
    }
  }

  // Fetch all required data for Home dashboard
  Future<void> fetchDashboardData() async {
    final authController = Get.find<AuthController>();
    final userId = authController.userProfile.value?.id ?? authController.currentUser?.id;

    if (userId == null) {
      errorMessage.value = 'User session not found. Please log in.';
      return;
    }

    isLoading.value = true;
    errorMessage.value = '';
    
    try {
      // 1. Fetch today's meals
      final now = DateTime.now();
      final todayList = await _mealRepository.fetchMealsForDate(userId, now);
      todayMeals.assignAll(todayList);

      // 2. Fetch all meals to compute overall statistics
      final allMeals = await _mealRepository.fetchAllMeals(userId);
      totalMealsCount.value = allMeals.length;

      // Reset specific counters
      int b = 0;
      int l = 0;
      int d = 0;
      int s = 0;

      for (var meal in allMeals) {
        switch (meal.mealType) {
          case 'Breakfast':
            b++;
            break;
          case 'Lunch':
            l++;
            break;
          case 'Dinner':
            d++;
            break;
          case 'Snack':
            s++;
            break;
        }
      }

      breakfastCount.value = b;
      lunchCount.value = l;
      dinnerCount.value = d;
      snackCount.value = s;

    } catch (e) {
      print('Error fetching dashboard statistics: $e');
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
