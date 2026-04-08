import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/swaq_colors.dart';
import '../../../shared/widgets/swaq_card.dart';

class StreakCard extends StatelessWidget {
  const StreakCard({
    super.key,
    required this.currentStreak,
    required this.longestStreak,
    required this.weekActivity,
  });

  final int currentStreak;
  final int longestStreak;
  final List<bool> weekActivity;

  static const _days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    return SwaqCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weekly streak', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final active = index < weekActivity.length && weekActivity[index];
              return Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: active
                          ? SwaqColors.accentGreen
                          : SwaqColors.glassWhite,
                      border: Border.all(
                        color: active
                            ? SwaqColors.accentGreen
                            : SwaqColors.glassBorder,
                        width: 1,
                      ),
                    ),
                    child: active
                        ? const Icon(
                            LucideIcons.check,
                            size: 16,
                            color: SwaqColors.bgPrimary,
                          )
                        : null,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _days[index],
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: active
                          ? SwaqColors.accentGreen
                          : SwaqColors.textTertiary,
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _StreakStat(
                  icon: LucideIcons.zap,
                  iconColor: SwaqColors.accentYellow,
                  value: currentStreak,
                  label: 'Current streak',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StreakStat(
                  icon: LucideIcons.clock,
                  iconColor: SwaqColors.accentBlue,
                  value: longestStreak,
                  label: 'Longest streak',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StreakStat extends StatelessWidget {
  const _StreakStat({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: SwaqDecorations.softFill(color: iconColor),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(SwaqRadii.md),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value day${value == 1 ? '' : 's'}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 2),
                Text(label, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
