import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mmealplan/core/theme/app_theme.dart';
import 'package:mmealplan/modules/auth/controllers/auth_controller.dart';
import 'package:mmealplan/modules/home/controllers/home_controller.dart';
import 'package:mmealplan/modules/meal_planner/controllers/meal_planner_controller.dart';
import 'package:mmealplan/widgets/meal_card.dart';
import 'package:mmealplan/widgets/status_widgets.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final homeController = Get.find<HomeController>();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: homeController.fetchDashboardData,
          color: AppTheme.primaryColor,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() {
                            final name = authController.userProfile.value?.name ?? 'User';
                            return Text(
                              'Hello, $name 👋',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primaryColor,
                                  ),
                            );
                          }),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat('EEEE, MMM dd').format(DateTime.now()),
                            style: const TextStyle(
                              color: AppTheme.textSecondaryColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Obx(() {
                      final name = authController.userProfile.value?.name ?? 'U';
                      final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';
                      return Container(
                        height: 48,
                        width: 48,
                        decoration: const BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          initial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      );
                    }),
                  ],
                ),
                
                const SizedBox(height: 28),
                
                // Dashboard Summary Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Weekly Planning',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Obx(() => Text(
                            '${homeController.totalMealsCount.value} Total Meals Scheduled',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          )),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () => homeController.changeTabIndex(1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Plan Now',
                                style: TextStyle(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 14,
                                color: AppTheme.primaryColor,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 32),
                
                // Quick Statistics Title
                const Text(
                  'Meal Distribution',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimaryColor,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Stats Grid
                Obx(() => GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.6,
                      children: [
                        _buildStatCard(
                          'Breakfast',
                          homeController.breakfastCount.value,
                          Icons.wb_sunny_outlined,
                          const Color(0xFFE5A93B),
                          const Color(0xFFFFF9EE),
                        ),
                        _buildStatCard(
                          'Lunch',
                          homeController.lunchCount.value,
                          Icons.lunch_dining_outlined,
                          AppTheme.primaryColor,
                          AppTheme.secondaryColor,
                        ),
                        _buildStatCard(
                          'Dinner',
                          homeController.dinnerCount.value,
                          Icons.dinner_dining_outlined,
                          const Color(0xFF6A5AE0),
                          const Color(0xFFF3F2FF),
                        ),
                        _buildStatCard(
                          'Snacks',
                          homeController.snackCount.value,
                          Icons.cookie_outlined,
                          const Color(0xFFE25C5C),
                          const Color(0xFFFFEEEE),
                        ),
                      ],
                    )),
                
                const SizedBox(height: 32),
                
                // Today's Meals Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Today's Menu",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimaryColor,
                      ),
                    ),
                    TextButton(
                      onPressed: () => homeController.changeTabIndex(1),
                      child: const Text('View Calendar'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                
                // Today's Meals List view
                Obx(() {
                  if (homeController.isLoading.value) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32.0),
                      child: CustomLoadingWidget(message: 'Updating menu...'),
                    );
                  }
                  
                  if (homeController.errorMessage.isNotEmpty) {
                    return CustomErrorWidget(
                      message: homeController.errorMessage.value,
                      onRetry: homeController.fetchDashboardData,
                    );
                  }

                  if (homeController.todayMeals.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryColor.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.no_food_outlined, color: AppTheme.textSecondaryColor, size: 36),
                          const SizedBox(height: 12),
                          const Text(
                            'No meals planned for today yet.',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: AppTheme.textPrimaryColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Schedule breakfast, lunch, or dinner to stay on track!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppTheme.textSecondaryColor,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              homeController.changeTabIndex(1);
                              // Trigger dialog to add meal in planner
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                Get.find<MealPlannerController>().openAddMealDialog();
                              });
                            },
                            child: const Text('+ Plan a Meal'),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: homeController.todayMeals.length,
                    itemBuilder: (context, index) {
                      final meal = homeController.todayMeals[index];
                      return MealCard(
                        meal: meal,
                        onEdit: () {
                          homeController.changeTabIndex(1);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            Get.find<MealPlannerController>().openEditMealDialog(meal);
                          });
                        },
                        onDelete: () {
                          homeController.changeTabIndex(1);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            Get.find<MealPlannerController>().confirmDeleteMeal(meal.id!);
                          });
                        },
                      );
                    },
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Dashboard Stats Card builder
  Widget _buildStatCard(
    String label,
    int count,
    IconData icon,
    Color color,
    Color bgColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF2F2), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  count.toString(),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimaryColor,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
