import 'package:flutter_test/flutter_test.dart';
import 'package:swaq_app/shared/models/meal_model.dart';

void main() {
  test('MealModel parses inline meal scan response payload', () {
    final meal = MealModel.fromJson({
      'meal_id': 'meal-456',
      'meal_type': 'dinner',
      'image_url': 'user-123/photo.jpg',
      'food_items': [
        {
          'id': 'item-1',
          'name': 'steamed rice',
          'confidence': 0.8,
          'estimated_portion': '1 bowl',
          'estimated_weight_g': 180,
          'calories': 210,
          'protein_g': 4.2,
          'carbs_g': 46,
          'fat_g': 0.4,
          'fiber_g': 0.8,
          'vitamins': [
            {
              'name': 'folate',
              'amount': 8,
              'unit': 'mcg',
              'daily_value_percent': 2,
            },
          ],
          'minerals': [
            {
              'name': 'iron',
              'amount': 0.6,
              'unit': 'mg',
              'daily_value_percent': 3,
            },
          ],
        },
      ],
      'total_calories': 210,
      'total_protein_g': 4.2,
      'total_carbs_g': 46,
      'total_fat_g': 0.4,
      'total_fiber_g': 0.8,
      'vitamins_summary': [
        {
          'name': 'folate',
          'amount': 8,
          'unit': 'mcg',
          'daily_value_percent': 2,
        },
      ],
      'minerals_summary': [
        {'name': 'iron', 'amount': 0.6, 'unit': 'mg', 'daily_value_percent': 3},
      ],
      'ai_provider': 'groq',
      'ai_model': 'meta-llama/llama-4-maverick',
      'analyzed_at': '2026-03-07T14:42:25.370741Z',
      'recommendations': ['You need more protein today.'],
    });

    expect(meal.id, 'meal-456');
    expect(meal.foodItems.single.mealId, 'meal-456');
    expect(meal.foodItems.single.vitamins['folate']?.amount, 8);
    expect(meal.mineralsSummary['iron']?.dvPercent, 3);
    expect(meal.recommendations, ['You need more protein today.']);
    expect(meal.createdAt.toUtc().year, 2026);
  });
}
