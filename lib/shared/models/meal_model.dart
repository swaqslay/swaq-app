import 'nutrition_model.dart';

Map<String, NutrientDetail> _parseNutrients(dynamic raw) {
  if (raw == null) return {};

  if (raw is List) {
    final result = <String, NutrientDetail>{};
    for (final item in raw) {
      final map = Map<String, dynamic>.from(item as Map);
      final name = map['name'] as String? ?? '';
      if (name.isEmpty) continue;
      result[name] = NutrientDetail.fromJson(map);
    }
    return result;
  }

  if (raw is Map) {
    final map = Map<String, dynamic>.from(raw);
    return map.map(
      (key, value) => MapEntry(
        key,
        NutrientDetail.fromJson(Map<String, dynamic>.from(value as Map)),
      ),
    );
  }

  return {};
}

List<Map<String, dynamic>> _nutrientsToJson(
  Map<String, NutrientDetail> nutrients,
) {
  return nutrients.entries
      .map((entry) => {'name': entry.key, ...entry.value.toJson()})
      .toList();
}

class MealFoodItem {
  const MealFoodItem({
    required this.id,
    this.mealId = '',
    required this.name,
    required this.confidence,
    required this.estimatedPortion,
    required this.estimatedWeightG,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.vitamins,
    required this.minerals,
    this.usdaFdcId,
  });

  final String id;
  final String mealId;
  final String name;
  final double confidence;
  final String estimatedPortion;
  final double estimatedWeightG;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final Map<String, NutrientDetail> vitamins;
  final Map<String, NutrientDetail> minerals;
  final int? usdaFdcId;

  int get confidencePercent => (confidence * 100).round();

  factory MealFoodItem.fromJson(
    Map<String, dynamic> j, {
    String parentMealId = '',
  }) {
    return MealFoodItem(
      id: j['id'] as String? ?? '',
      mealId: j['meal_id'] as String? ?? parentMealId,
      name: j['name'] as String? ?? 'Unknown item',
      confidence: (j['confidence'] as num?)?.toDouble() ?? 0,
      estimatedPortion: j['estimated_portion'] as String? ?? '1 serving',
      estimatedWeightG: (j['estimated_weight_g'] as num?)?.toDouble() ?? 0,
      calories: (j['calories'] as num?)?.toDouble() ?? 0,
      proteinG: (j['protein_g'] as num?)?.toDouble() ?? 0,
      carbsG: (j['carbs_g'] as num?)?.toDouble() ?? 0,
      fatG: (j['fat_g'] as num?)?.toDouble() ?? 0,
      fiberG: (j['fiber_g'] as num?)?.toDouble() ?? 0,
      vitamins: _parseNutrients(j['vitamins']),
      minerals: _parseNutrients(j['minerals']),
      usdaFdcId: j['usda_fdc_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'meal_id': mealId,
    'name': name,
    'confidence': confidence,
    'estimated_portion': estimatedPortion,
    'estimated_weight_g': estimatedWeightG,
    'calories': calories,
    'protein_g': proteinG,
    'carbs_g': carbsG,
    'fat_g': fatG,
    'fiber_g': fiberG,
    'vitamins': _nutrientsToJson(vitamins),
    'minerals': _nutrientsToJson(minerals),
    'usda_fdc_id': usdaFdcId,
  };
}

class MealModel {
  const MealModel({
    required this.id,
    required this.userId,
    required this.mealType,
    required this.totalCalories,
    required this.totalProteinG,
    required this.totalCarbsG,
    required this.totalFatG,
    required this.totalFiberG,
    required this.aiProvider,
    required this.aiModel,
    required this.aiConfidenceAvg,
    required this.isManuallyEdited,
    required this.createdAt,
    required this.foodItems,
    this.vitaminsSummary = const {},
    this.mineralsSummary = const {},
    this.recommendations = const [],
    this.imageUrl,
    this.notes,
  });

  final String id;
  final String userId;
  final String mealType;
  final double totalCalories;
  final double totalProteinG;
  final double totalCarbsG;
  final double totalFatG;
  final double totalFiberG;
  final String aiProvider;
  final String aiModel;
  final double aiConfidenceAvg;
  final bool isManuallyEdited;
  final DateTime createdAt;
  final List<MealFoodItem> foodItems;
  final Map<String, NutrientDetail> vitaminsSummary;
  final Map<String, NutrientDetail> mineralsSummary;
  final List<String> recommendations;
  final String? imageUrl;
  final String? notes;

  String get mealTypeLabel {
    if (mealType.isEmpty) return 'Meal';
    return mealType[0].toUpperCase() + mealType.substring(1);
  }

  int get foodItemCount => foodItems.length;

  String get formattedTime {
    final localTime = createdAt.toLocal();
    final h = localTime.hour;
    final m = localTime.minute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour = h % 12 == 0 ? 12 : h % 12;
    return '$hour:$m $period';
  }

  factory MealModel.fromJson(Map<String, dynamic> j) {
    final mealId = (j['id'] ?? j['meal_id']) as String;
    final timestamp =
        (j['created_at'] ?? j['analyzed_at']) as String? ??
        DateTime.now().toUtc().toIso8601String();

    return MealModel(
      id: mealId,
      userId: j['user_id'] as String? ?? '',
      mealType: j['meal_type'] as String? ?? 'meal',
      totalCalories: (j['total_calories'] as num?)?.toDouble() ?? 0,
      totalProteinG: (j['total_protein_g'] as num?)?.toDouble() ?? 0,
      totalCarbsG: (j['total_carbs_g'] as num?)?.toDouble() ?? 0,
      totalFatG: (j['total_fat_g'] as num?)?.toDouble() ?? 0,
      totalFiberG: (j['total_fiber_g'] as num?)?.toDouble() ?? 0,
      aiProvider: j['ai_provider'] as String? ?? 'unknown',
      aiModel: j['ai_model'] as String? ?? '',
      aiConfidenceAvg: (j['ai_confidence_avg'] as num?)?.toDouble() ?? 0.0,
      isManuallyEdited: j['is_manually_edited'] as bool? ?? false,
      createdAt: DateTime.parse(timestamp),
      foodItems: (j['food_items'] as List<dynamic>? ?? [])
          .map(
            (e) => MealFoodItem.fromJson(
              Map<String, dynamic>.from(e as Map),
              parentMealId: mealId,
            ),
          )
          .toList(),
      vitaminsSummary: _parseNutrients(j['vitamins_summary']),
      mineralsSummary: _parseNutrients(j['minerals_summary']),
      recommendations: List<String>.from(
        j['recommendations'] as List<dynamic>? ?? const [],
      ),
      imageUrl: j['image_url'] as String?,
      notes: j['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'meal_id': id,
    'user_id': userId,
    'meal_type': mealType,
    'total_calories': totalCalories,
    'total_protein_g': totalProteinG,
    'total_carbs_g': totalCarbsG,
    'total_fat_g': totalFatG,
    'total_fiber_g': totalFiberG,
    'ai_provider': aiProvider,
    'ai_model': aiModel,
    'ai_confidence_avg': aiConfidenceAvg,
    'is_manually_edited': isManuallyEdited,
    'analyzed_at': createdAt.toUtc().toIso8601String(),
    'food_items': foodItems.map((item) => item.toJson()).toList(),
    'vitamins_summary': _nutrientsToJson(vitaminsSummary),
    'minerals_summary': _nutrientsToJson(mineralsSummary),
    'recommendations': recommendations,
    'image_url': imageUrl,
    'notes': notes,
  };
}
