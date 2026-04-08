import 'package:flutter/material.dart';

import '../../../core/theme/swaq_colors.dart';
import '../../../shared/widgets/swaq_card.dart';
import '../../../shared/widgets/swaq_progress_bar.dart';

class NutrientCard extends StatelessWidget {
  const NutrientCard({
    super.key,
    required this.label,
    required this.percent,
    required this.color,
  });

  final String label;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SwaqCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: SwaqDecorations.softFill(color: color),
            child: Text(
              label.toUpperCase(),
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: color),
            ),
          ),
          const Spacer(),
          Text(
            '${percent.toInt()}%',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontSize: 34,
              color: color,
              letterSpacing: -1.4,
            ),
          ),
          const SizedBox(height: 4),
          Text('Daily value', style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          SwaqProgressBar(value: percent / 100, height: 6),
        ],
      ),
    );
  }
}
