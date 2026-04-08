class NutrientDetail {
  const NutrientDetail({
    required this.amount,
    required this.unit,
    required this.dvPercent,
  });

  final double amount;
  final String unit;
  final double dvPercent;

  factory NutrientDetail.fromJson(Map<String, dynamic> j) => NutrientDetail(
    amount: (j['amount'] as num).toDouble(),
    unit: j['unit'] as String,
    dvPercent:
        ((j['dv_percent'] ?? j['daily_value_percent']) as num?)?.toDouble() ??
        0.0,
  );

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'unit': unit,
    'daily_value_percent': dvPercent,
  };
}

class NutritionSummary {
  const NutritionSummary({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    this.vitamins = const {},
    this.minerals = const {},
  });

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final Map<String, NutrientDetail> vitamins;
  final Map<String, NutrientDetail> minerals;

  factory NutritionSummary.fromJson(Map<String, dynamic> j) {
    Map<String, NutrientDetail> parseNutrients(dynamic raw) {
      if (raw == null) return {};
      if (raw is List) {
        final result = <String, NutrientDetail>{};
        for (final item in raw) {
          final map = item as Map<String, dynamic>;
          final name = map['name'] as String;
          result[name] = NutrientDetail.fromJson(map);
        }
        return result;
      }
      if (raw is Map) {
        final map = raw as Map<String, dynamic>;
        return map.map(
          (k, v) =>
              MapEntry(k, NutrientDetail.fromJson(v as Map<String, dynamic>)),
        );
      }
      return {};
    }

    return NutritionSummary(
      calories: (j['calories'] as num?)?.toDouble() ?? 0,
      proteinG: (j['protein_g'] as num?)?.toDouble() ?? 0,
      carbsG: (j['carbs_g'] as num?)?.toDouble() ?? 0,
      fatG: (j['fat_g'] as num?)?.toDouble() ?? 0,
      fiberG: (j['fiber_g'] as num?)?.toDouble() ?? 0,
      vitamins: parseNutrients(j['vitamins']),
      minerals: parseNutrients(j['minerals']),
    );
  }
}
