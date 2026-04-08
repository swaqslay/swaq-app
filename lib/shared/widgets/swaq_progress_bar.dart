import 'package:flutter/material.dart';

import '../../core/theme/swaq_colors.dart';

class SwaqProgressBar extends StatelessWidget {
  const SwaqProgressBar({
    super.key,
    required this.value,
    this.height = 4,
    this.animate = true,
  });

  final double value;
  final double height;
  final bool animate;

  Color _colorForValue(double currentValue) {
    if (currentValue > 1.0) return SwaqColors.accentPurple;
    if (currentValue >= 0.71) return SwaqColors.success;
    if (currentValue >= 0.31) return SwaqColors.warning;
    return SwaqColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    final progress = value.clamp(0.0, 1.0);
    final color = _colorForValue(value);

    return LayoutBuilder(
      builder: (context, constraints) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(height),
          child: Container(
            height: height,
            color: SwaqColors.glassWhite,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.02),
                          Colors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                TweenAnimationBuilder<double>(
                  duration: animate
                      ? const Duration(milliseconds: 700)
                      : Duration.zero,
                  curve: Curves.easeOutCubic,
                  tween: Tween<double>(end: progress),
                  builder: (context, animatedValue, _) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: constraints.maxWidth * animatedValue,
                      height: height,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color.withValues(alpha: 0.68), color],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.28),
                            blurRadius: 14,
                            spreadRadius: -6,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
