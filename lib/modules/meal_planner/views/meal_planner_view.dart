import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mmealplan/core/theme/app_theme.dart';
import 'package:mmealplan/modules/meal_planner/controllers/meal_planner_controller.dart';
import 'package:mmealplan/widgets/meal_card.dart';
import 'package:mmealplan/widgets/status_widgets.dart';

class MealPlannerView extends StatelessWidget {
  const MealPlannerView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MealPlannerController>();

    return Scaffold(
      appBar: AppBar(
        title: Obx(() {
          if (controller.isSearching.value) {
            return TextField(
              controller: controller.searchController,
              autofocus: true,
              style: const TextStyle(color: AppTheme.textPrimaryColor, fontSize: 16),
              decoration: const InputDecoration(
                hintText: 'Search planned meals...',
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: controller.performSearch,
            );
          }
          return const Text('Meal Planner');
        }),
        actions: [
          Obx(() => IconButton(
                icon: Icon(
                  controller.isSearching.value ? Icons.close_rounded : Icons.search_rounded,
                  color: AppTheme.primaryColor,
                ),
                onPressed: () {
                  controller.toggleSearchMode(!controller.isSearching.value);
                },
              ))
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Calendar strip & Category pills (Only show when NOT searching)
            Obx(() {
              if (controller.isSearching.value) return const SizedBox.shrink();
              return Column(
                children: [
                  const SizedBox(height: 8),
                  // Horizontal Date Picker
                  SizedBox(
                    height: 84,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: controller.calendarDates.length,
                      itemBuilder: (context, index) {
                        final date = controller.calendarDates[index];
                        final isSelected = DateFormat('yyyy-MM-dd').format(date) ==
                            DateFormat('yyyy-MM-dd').format(controller.selectedDate.value);
                        final dayName = DateFormat('E').format(date); // e.g. Mon, Tue
                        final dayNum = DateFormat('dd').format(date); // e.g. 05

                        return GestureDetector(
                          onTap: () => controller.selectDate(date),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 58,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              gradient: isSelected ? AppTheme.primaryGradient : null,
                              color: isSelected ? null : AppTheme.secondaryColor.withValues(alpha: 0.4),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? Colors.transparent : const Color(0xFFEDF2F2),
                                width: 1.2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  dayName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white70 : AppTheme.textSecondaryColor,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  dayNum,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.white : AppTheme.textPrimaryColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Category filters scrollable list
                  SizedBox(
                    height: 38,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: 5,
                      itemBuilder: (context, index) {
                        final categories = ['All', 'Breakfast', 'Lunch', 'Dinner', 'Snack'];
                        final cat = categories[index];
                        final isSelected = controller.selectedCategory.value == cat;

                        return Container(
                          margin: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(cat),
                            selected: isSelected,
                            onSelected: (_) => controller.selectCategory(cat),
                            selectedColor: AppTheme.primaryColor,
                            backgroundColor: AppTheme.secondaryColor.withValues(alpha: 0.5),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            showCheckmark: false,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide.none,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              );
            }),

            const Divider(color: Color(0xFFEDF2F2), thickness: 1.2),

            // Daily List OR Search results
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  if (controller.isSearching.value) {
                    controller.performSearch(controller.searchController.text);
                  } else {
                    controller.fetchMeals();
                  }
                },
                color: AppTheme.primaryColor,
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const CustomLoadingWidget(message: 'Loading scheduled meals...');
                  }

                  if (controller.errorMessage.isNotEmpty) {
                    return CustomErrorWidget(
                      message: controller.errorMessage.value,
                      onRetry: controller.fetchMeals,
                    );
                  }

                  // 1. Search Results List
                  if (controller.isSearching.value) {
                    if (controller.searchResults.isEmpty) {
                      return const CustomEmptyStateWidget(
                        title: 'No Search Results',
                        description: 'We couldn\'t find any meals matching that name.',
                        icon: Icons.search_off_rounded,
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: controller.searchResults.length,
                      itemBuilder: (context, index) {
                        final meal = controller.searchResults[index];
                        return MealCard(
                          meal: meal,
                          onEdit: () => controller.openEditMealDialog(meal),
                          onDelete: () => controller.confirmDeleteMeal(meal.id!),
                        );
                      },
                    );
                  }

                  // 2. Normal Day Planner List
                  if (controller.meals.isEmpty) {
                    final dateFormatted = DateFormat('MMM dd').format(controller.selectedDate.value);
                    return CustomEmptyStateWidget(
                      title: 'No Meals Planned',
                      description: 'No meals scheduled for $dateFormatted under ${controller.selectedCategory.value}.',
                      icon: Icons.no_food_outlined,
                      actionText: 'Schedule Meal',
                      onActionPressed: controller.openAddMealDialog,
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: controller.meals.length,
                    itemBuilder: (context, index) {
                      final meal = controller.meals[index];
                      return MealCard(
                        meal: meal,
                        onEdit: () => controller.openEditMealDialog(meal),
                        onDelete: () => controller.confirmDeleteMeal(meal.id!),
                      );
                    },
                  );
                }),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Obx(() {
        if (controller.isSearching.value) return const SizedBox.shrink();
        return FloatingActionButton(
          onPressed: controller.openAddMealDialog,
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(Icons.add, size: 28),
        );
      }),
    );
  }
}
