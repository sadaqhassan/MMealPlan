import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:mmealplan/core/theme/app_theme.dart';
import 'package:mmealplan/modules/meal_planner/controllers/meal_planner_controller.dart';
import 'package:mmealplan/widgets/custom_button.dart';
import 'package:mmealplan/widgets/custom_textfield.dart';

class AddEditMealSheet extends StatelessWidget {
  final bool isEdit;
  final String? mealId;

  const AddEditMealSheet({
    super.key,
    required this.isEdit,
    this.mealId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MealPlannerController>();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEdit ? 'Edit Planned Meal' : 'Schedule New Meal',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close_rounded),
                    style: IconButton.styleFrom(
                      backgroundColor: AppTheme.secondaryColor,
                      foregroundColor: AppTheme.primaryColor,
                    ),
                  )
                ],
              ),
              const SizedBox(height: 24),

              // Title input
              CustomTextField(
                controller: controller.titleController,
                labelText: 'Meal Name',
                hintText: 'e.g., Avocado Toast with Poached Egg',
                prefixIcon: Icons.restaurant_menu_rounded,
                validator: (val) => val == null || val.trim().isEmpty ? 'Meal name is required' : null,
              ),
              const SizedBox(height: 20),

              // Description input
              CustomTextField(
                controller: controller.descriptionController,
                labelText: 'Description / Notes',
                hintText: 'e.g., 2 slices whole wheat toast, 1/2 avocado, chili flakes',
                prefixIcon: Icons.notes_rounded,
                maxLines: 3,
              ),
              const SizedBox(height: 20),

              // Meal Type Choicechips
              const Text(
                'Meal Type',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 10),
              Obx(() => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ['Breakfast', 'Lunch', 'Dinner', 'Snack'].map((type) {
                      final isSelected = controller.inputMealType.value == type;
                      return ChoiceChip(
                        label: Text(type),
                        selected: isSelected,
                        onSelected: (selected) {
                          if (selected) {
                            controller.inputMealType.value = type;
                          }
                        },
                        selectedColor: AppTheme.primaryColor,
                        backgroundColor: AppTheme.secondaryColor,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        showCheckmark: false,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide.none,
                        ),
                      );
                    }).toList(),
                  )),
              const SizedBox(height: 24),

              // Date selection triggering native datepicker
              const Text(
                'Date',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryColor,
                ),
              ),
              const SizedBox(height: 8),
              Obx(() {
                final dateFormatted = DateFormat('EEEE, MMMM dd, yyyy').format(controller.inputDate.value);
                return InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: controller.inputDate.value,
                      firstDate: DateTime.now().subtract(const Duration(days: 365)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: AppTheme.primaryColor,
                              onPrimary: Colors.white,
                              onSurface: AppTheme.textPrimaryColor,
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      controller.inputDate.value = picked;
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F7F7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          dateFormatted,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textPrimaryColor,
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: AppTheme.primaryColor,
                        ),
                      ],
                    ),
                  ),
                );
              }),
              
              const SizedBox(height: 36),

              // Save Action
              Obx(() => CustomButton(
                    text: isEdit ? 'Save Changes' : 'Schedule Meal',
                    isLoading: controller.isLoading.value,
                    onPressed: () => controller.saveMeal(isEdit: isEdit, mealId: mealId),
                  )),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
