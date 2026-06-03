import 'package:flutter/material.dart';
import 'package:mmealplan/core/theme/app_theme.dart';
import 'package:mmealplan/data/models/meal_model.dart';

class MealCard extends StatelessWidget {
  final MealModel meal;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const MealCard({
    super.key,
    required this.meal,
    required this.onEdit,
    required this.onDelete,
  });

  Color _getMealColor() {
    switch (meal.mealType) {
      case 'Breakfast':
        return const Color(0xFFE5A93B); // Warm honey yellow
      case 'Lunch':
        return AppTheme.primaryColor; // Pine green
      case 'Dinner':
        return const Color(0xFF6A5AE0); // Royal blue/purple
      case 'Snack':
        return const Color(0xFFE25C5C); // Sunset red
      default:
        return AppTheme.textSecondaryColor;
    }
  }

  Color _getMealBgColor() {
    switch (meal.mealType) {
      case 'Breakfast':
        return const Color(0xFFFFF9EE);
      case 'Lunch':
        return AppTheme.secondaryColor;
      case 'Dinner':
        return const Color(0xFFF3F2FF);
      case 'Snack':
        return const Color(0xFFFFEEEE);
      default:
        return const Color(0xFFF6F8F8);
    }
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _getMealColor();
    final typeBgColor = _getMealBgColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF2F2), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left decorative line colored by meal type
              Container(
                width: 6,
                color: typeColor,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                // Badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: typeBgColor,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    meal.mealType,
                                    style: TextStyle(
                                      color: typeColor,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              meal.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimaryColor,
                              ),
                            ),
                            if (meal.description != null && meal.description!.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                meal.description!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textSecondaryColor,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // Options popup menu
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert,
                          color: AppTheme.textSecondaryColor,
                        ),
                        surfaceTintColor: Colors.white,
                        onSelected: (value) {
                          if (value == 'edit') {
                            onEdit();
                          } else if (value == 'delete') {
                            onDelete();
                          }
                        },
                        itemBuilder: (BuildContext context) => [
                          const PopupMenuItem<String>(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_rounded, size: 18, color: AppTheme.primaryColor),
                                SizedBox(width: 8),
                                Text('Edit Meal'),
                              ],
                            ),
                          ),
                          const PopupMenuItem<String>(
                            value: 'delete',
                            child: Row(
                              children: [
                                Icon(Icons.delete_outline_rounded, size: 18, color: AppTheme.errorColor),
                                SizedBox(width: 8),
                                Text('Delete Meal', style: TextStyle(color: AppTheme.errorColor)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
