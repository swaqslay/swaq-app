import 'meal_model.dart';

class DailyTargets {
  const DailyTargets({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });

  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;

  factory DailyTargets.fromJson(Map<String, dynamic> j) => DailyTargets(
    calories: j['calories'] as int,
    proteinG: j['protein_g'] as int,
    carbsG: j['carbs_g'] as int,
    fatG: j['fat_g'] as int,
  );
}

class DailyConsumed {
  const DailyConsumed({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.vitamins,
    required this.minerals,
  });

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final Map<String, double> vitamins; // nutrient_key → dv_percent
  final Map<String, double> minerals;

  factory DailyConsumed.fromJson(Map<String, dynamic> j) => DailyConsumed(
    calories: (j['calories'] as num).toDouble(),
    proteinG: (j['protein_g'] as num).toDouble(),
    carbsG: (j['carbs_g'] as num).toDouble(),
    fatG: (j['fat_g'] as num).toDouble(),
    fiberG: (j['fiber_g'] as num).toDouble(),
    vitamins: Map<String, double>.from(
      (j['vitamins'] as Map<String, dynamic>? ?? {}).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
    ),
    minerals: Map<String, double>.from(
      (j['minerals'] as Map<String, dynamic>? ?? {}).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
    ),
  );
}

class TodayDashboard {
  const TodayDashboard({
    required this.consumed,
    required this.targets,
    required this.meals,
    required this.recommendations,
    required this.currentStreak,
    required this.longestStreak,
    required this.weekActivity,
  });

  final DailyConsumed consumed;
  final DailyTargets targets;
  final List<MealModel> meals;
  final List<String> recommendations;
  final int currentStreak;
  final int longestStreak;
  final List<bool> weekActivity;

  double get calorieRatio =>
      targets.calories > 0 ? consumed.calories / targets.calories : 0.0;

  factory TodayDashboard.fromJson(Map<String, dynamic> j) => TodayDashboard(
    consumed: DailyConsumed.fromJson(j['consumed'] as Map<String, dynamic>),
    targets: DailyTargets.fromJson(j['targets'] as Map<String, dynamic>),
    meals: (j['meals'] as List<dynamic>? ?? [])
        .map((e) => MealModel.fromJson(e as Map<String, dynamic>))
        .toList(),
    recommendations: List<String>.from(j['recommendations'] as List? ?? []),
    currentStreak: j['current_streak'] as int? ?? 0,
    longestStreak: j['longest_streak'] as int? ?? 0,
    weekActivity: List<bool>.from(
      j['week_activity'] as List? ?? List.filled(7, false),
    ),
  );
}

class WeeklyDashboard {
  const WeeklyDashboard({
    required this.dailyCalories,
    required this.avgProteinG,
    required this.avgCarbsG,
    required this.avgFatG,
    required this.nutrientAverages,
    required this.dayLabels,
  });

  final List<double> dailyCalories; // 7 values Mon→Sun
  final double avgProteinG;
  final double avgCarbsG;
  final double avgFatG;
  final Map<String, double> nutrientAverages; // dv_percent averages
  final List<String> dayLabels;

  factory WeeklyDashboard.fromJson(Map<String, dynamic> j) => WeeklyDashboard(
    dailyCalories:
        (j['daily_calories'] as List?)
            ?.map((e) => (e as num).toDouble())
            .toList() ??
        [],
    avgProteinG: (j['avg_protein_g'] as num?)?.toDouble() ?? 0,
    avgCarbsG: (j['avg_carbs_g'] as num?)?.toDouble() ?? 0,
    avgFatG: (j['avg_fat_g'] as num?)?.toDouble() ?? 0,
    nutrientAverages: Map<String, double>.from(
      (j['nutrient_averages'] as Map<String, dynamic>? ?? {}).map(
        (k, v) => MapEntry(k, (v as num).toDouble()),
      ),
    ),
    dayLabels: List<String>.from(
      j['day_labels'] as List? ?? ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    ),
  );
}
