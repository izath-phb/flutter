// data/food_data.dart
import '../models/food_recommendation.dart';

class FoodData {
  static const List<FoodItem> foods = [
    // Low Calorie Foods (< 200 kcal/100g)
    FoodItem(
      name: 'Bayam Rebus',
      caloriesPer100g: 23,
      protein: 2.9,
      carbs: 3.6,
      fat: 0.4,
      category: 'low_calorie',
      mealType: 'lunch',
      suitableFor: ['normal', 'overweight', 'obesitas'],
    ),
    FoodItem(
      name: 'Tomat Segar',
      caloriesPer100g: 18,
      protein: 0.9,
      carbs: 3.9,
      fat: 0.2,
      category: 'low_calorie',
      mealType: 'snack',
      suitableFor: ['normal', 'overweight', 'obesitas', 'kurus'],
    ),
    // Balanced Foods
    FoodItem(
      name: 'Ayam Dada Rebus',
      caloriesPer100g: 165,
      protein: 31,
      carbs: 0,
      fat: 3.6,
      category: 'balanced',
      mealType: 'lunch',
      suitableFor: ['normal', 'overweight', 'kurus'],
    ),
    FoodItem(
      name: 'Nasi Merah',
      caloriesPer100g: 111,
      protein: 2.7,
      carbs: 23,
      fat: 0.9,
      category: 'balanced',
      mealType: 'lunch',
      suitableFor: ['normal', 'overweight', 'kurus'],
    ),
    // High Calorie Foods
    FoodItem(
      name: 'Almond',
      caloriesPer100g: 579,
      protein: 21.2,
      carbs: 21.6,
      fat: 49.9,
      category: 'high_calorie',
      mealType: 'snack',
      suitableFor: ['normal', 'kurus'],
    ),
    FoodItem(
      name: 'Avocado',
      caloriesPer100g: 160,
      protein: 2,
      carbs: 8.5,
      fat: 14.7,
      category: 'high_calorie',
      mealType: 'snack',
      suitableFor: ['normal', 'kurus'],
    ),
  ];

  static const List<ScheduleItem> dailySchedule = [
    // Ini hanya contoh data, karena tab Jadwal diganti dengan Minum dan Tidur
  ];

  static const List<ExerciseItem> exercises = [
    ExerciseItem(
      name: 'Jalan Kaki',
      type: 'cardio',
      caloriesPerMinute: 3.3,
      description: 'Aktivitas ringan untuk membakar kalori',
      suitableFor: ['normal', 'overweight', 'obesitas', 'kurus'],
    ),
    ExerciseItem(
      name: 'Lari',
      type: 'cardio',
      caloriesPerMinute: 8.3,
      description: 'Olahraga kardio intensif',
      suitableFor: ['normal', 'overweight', 'kurus'],
    ),
    ExerciseItem(
      name: 'Push-up',
      type: 'strength',
      caloriesPerMinute: 7,
      description: 'Latihan kekuatan untuk dada dan lengan',
      suitableFor: ['normal', 'overweight', 'kurus'],
    ),
  ];

  static List<FoodItem> getFoodsByCategory(String category, String bmiStatus) {
    return foods
        .where(
          (food) =>
              food.category == category &&
              food.suitableFor.contains(bmiStatus.toLowerCase()),
        )
        .toList();
  }
}
