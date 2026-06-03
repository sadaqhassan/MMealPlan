import 'package:intl/intl.dart';

class MealModel {
  final String? id;
  final String userId;
  final String title;
  final String? description;
  final String mealType; // 'Breakfast', 'Lunch', 'Dinner', 'Snack'
  final DateTime date;
  final DateTime? createdAt;

  MealModel({
    this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.mealType,
    required this.date,
    this.createdAt,
  });

  factory MealModel.fromJson(Map<String, dynamic> json) {
    return MealModel(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      mealType: json['meal_type'] as String,
      date: json['date'] != null 
          ? DateTime.parse(json['date'] as String) 
          : DateTime.now(),
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'user_id': userId,
      'title': title,
      'description': description,
      'meal_type': mealType,
      'date': DateFormat('yyyy-MM-dd').format(date),
    };
    
    if (id != null) {
      data['id'] = id;
    }
    
    return data;
  }

  MealModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? mealType,
    DateTime? date,
    DateTime? createdAt,
  }) {
    return MealModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      mealType: mealType ?? this.mealType,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
