import 'package:flutter/material.dart';

import '../../core/theme/swaq_colors.dart';

class SwaqIconBadge extends StatelessWidget {
  const SwaqIconBadge({
    super.key,
    required this.icon,
    required this.accentColor,
    this.size = 48,
    this.iconSize = 22,
  });

  final IconData icon;
  final Color accentColor;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SwaqRadii.md),
        gradient: LinearGradient(
          colors: [
            accentColor.withValues(alpha: 0.22),
            accentColor.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(
          color: accentColor.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: Icon(icon, color: accentColor, size: iconSize),
    );
  }
}
