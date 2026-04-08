class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.isPremium,
    required this.isActive,
    this.profile,
  });

  final String id;
  final String email;
  final String name;
  final bool isPremium;
  final bool isActive;
  final UserProfileModel? profile;

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: j['id'] as String,
    email: j['email'] as String,
    name: j['name'] as String,
    isPremium: j['is_premium'] as bool? ?? false,
    isActive: j['is_active'] as bool? ?? true,
    profile: j['profile'] != null
        ? UserProfileModel.fromJson(j['profile'] as Map<String, dynamic>)
        : null,
  );

  /// Returns the user's initials (up to 2 chars).
  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return name.substring(0, name.length.clamp(0, 2)).toUpperCase();
  }
}

class UserProfileModel {
  const UserProfileModel({
    required this.id,
    required this.userId,
    required this.age,
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    required this.activityLevel,
    required this.healthGoal,
    required this.dietaryRestrictions,
    required this.bmi,
    required this.dailyCalorieTarget,
    required this.dailyProteinTargetG,
    required this.dailyCarbTargetG,
    required this.dailyFatTargetG,
  });

  final String id;
  final String userId;
  final int age;
  final String gender;
  final double heightCm;
  final double weightKg;
  final String activityLevel;
  final String healthGoal;
  final List<String> dietaryRestrictions;
  final double bmi;
  final int dailyCalorieTarget;
  final int dailyProteinTargetG;
  final int dailyCarbTargetG;
  final int dailyFatTargetG;

  String get bmiCategory {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Overweight';
    return 'Obese';
  }

  String get goalLabel {
    switch (healthGoal) {
      case 'lose_weight':
        return 'Lose Weight';
      case 'gain_weight':
        return 'Gain Weight';
      case 'build_muscle':
        return 'Build Muscle';
      default:
        return 'Maintain';
    }
  }

  String get activityLabel {
    switch (activityLevel) {
      case 'sedentary':
        return 'Sedentary';
      case 'light':
        return 'Light';
      case 'active':
        return 'Active';
      case 'very_active':
        return 'Very Active';
      default:
        return 'Moderate';
    }
  }

  factory UserProfileModel.fromJson(Map<String, dynamic> j) => UserProfileModel(
    id: j['id'] as String? ?? '',
    userId: j['user_id'] as String? ?? '',
    age: j['age'] as int,
    gender: j['gender'] as String,
    heightCm: (j['height_cm'] as num).toDouble(),
    weightKg: (j['weight_kg'] as num).toDouble(),
    activityLevel: j['activity_level'] as String? ?? 'moderate',
    healthGoal: j['health_goal'] as String? ?? 'maintain',
    dietaryRestrictions: List<String>.from(
      j['dietary_restrictions'] as List? ?? [],
    ),
    bmi: (j['bmi'] as num).toDouble(),
    dailyCalorieTarget: j['daily_calorie_target'] as int,
    dailyProteinTargetG: j['daily_protein_target_g'] as int,
    dailyCarbTargetG: j['daily_carb_target_g'] as int,
    dailyFatTargetG: j['daily_fat_target_g'] as int,
  );

  Map<String, dynamic> toJson() => {
    'age': age,
    'gender': gender,
    'height_cm': heightCm,
    'weight_kg': weightKg,
    'activity_level': activityLevel,
    'health_goal': healthGoal,
    'dietary_restrictions': dietaryRestrictions,
  };
}
