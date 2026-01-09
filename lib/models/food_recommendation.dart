// models/food_recommendation.dart
class FoodItem {
  final String name;
  final double caloriesPer100g;
  final double protein;
  final double carbs;
  final double fat;
  final String category; // 'low_calorie', 'high_calorie', 'balanced'
  final String mealType; // 'breakfast', 'lunch', 'dinner', 'snack'
  final List<String>
  suitableFor; // ['kurus', 'normal', 'overweight', 'obesitas']

  const FoodItem({
    required this.name,
    required this.caloriesPer100g,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.category,
    required this.mealType,
    required this.suitableFor,
  });
}

class ScheduleItem {
  final String time;
  final String activity;
  final String description;
  final int durationMinutes;
  final String intensity; // 'low', 'medium', 'high'
  final List<String>
  suitableFor; // ['kurus', 'normal', 'overweight', 'obesitas']

  const ScheduleItem({
    required this.time,
    required this.activity,
    required this.description,
    required this.durationMinutes,
    required this.intensity,
    required this.suitableFor,
  });
}

class ExerciseItem {
  final String name;
  final String type; // 'cardio', 'strength', 'flexibility'
  final double caloriesPerMinute;
  final String description;
  final List<String> suitableFor;

  const ExerciseItem({
    required this.name,
    required this.type,
    required this.caloriesPerMinute,
    required this.description,
    required this.suitableFor,
  });
}
