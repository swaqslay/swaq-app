import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/swaq_colors.dart';
import '../../../shared/widgets/swaq_card.dart';

class MealCard extends StatelessWidget {
  const MealCard({
    super.key,
    required this.mealType,
    required this.calories,
    required this.time,
    this.imageUrl,
    this.onTap,
  });

  final String mealType;
  final int calories;
  final String time;
  final String? imageUrl;
  final VoidCallback? onTap;

  IconData get _mealIcon {
    switch (mealType.toLowerCase()) {
      case 'breakfast':
        return LucideIcons.sunrise;
      case 'lunch':
        return LucideIcons.sun;
      case 'dinner':
        return LucideIcons.moon;
      default:
        return LucideIcons.cookie;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SwaqCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: SwaqDecorations.softFill(
                  color: SwaqColors.accentGreen,
                ),
                child: Icon(_mealIcon, size: 18, color: SwaqColors.accentGreen),
              ),
              const Spacer(),
              Icon(
                LucideIcons.arrowUpRight,
                size: 16,
                color: SwaqColors.textTertiary,
              ),
            ],
          ),
          const Spacer(),
          Text(
            mealType,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(
            '$calories cal',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontSize: 28,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(time, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
