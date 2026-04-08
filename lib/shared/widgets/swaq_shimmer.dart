import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../core/theme/swaq_colors.dart';

class SwaqShimmer extends StatelessWidget {
  const SwaqShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: SwaqColors.bgTertiary,
      highlightColor: SwaqColors.glassStrong,
      period: const Duration(milliseconds: 1500),
      child: child,
    );
  }
}

class SwaqShimmerBox extends StatelessWidget {
  const SwaqShimmerBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 12,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return SwaqShimmer(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: SwaqColors.bgCard,
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(color: SwaqColors.glassBorder, width: 1),
        ),
      ),
    );
  }
}
