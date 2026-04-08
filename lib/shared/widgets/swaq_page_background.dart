import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/swaq_colors.dart';

class SwaqPageBackground extends StatelessWidget {
  const SwaqPageBackground({
    super.key,
    required this.child,
    this.topGlow = SwaqColors.accentBlue,
    this.bottomGlow = SwaqColors.accentGreen,
    this.showMesh = true,
  });

  final Widget child;
  final Color topGlow;
  final Color bottomGlow;
  final bool showMesh;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(gradient: SwaqGradients.background),
          ),
        ),
        if (showMesh) ...[
          Positioned(
            top: -140,
            right: -100,
            child: _GlowOrb(color: topGlow, width: 320, height: 320),
          ),
          Positioned(
            bottom: -180,
            left: -120,
            child: _GlowOrb(color: bottomGlow, width: 360, height: 360),
          ),
          Positioned(
            top: 220,
            left: -140,
            child: _GlowOrb(
              color: SwaqColors.accentPink,
              width: 240,
              height: 240,
              opacity: 0.14,
            ),
          ),
        ],
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  SwaqColors.bgPrimary.withValues(alpha: 0.24),
                  SwaqColors.bgPrimary.withValues(alpha: 0.52),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({
    required this.color,
    required this.width,
    required this.height,
    this.opacity = 0.22,
  });

  final Color color;
  final double width;
  final double height;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 72, sigmaY: 72),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: SwaqGradients.orb(color, opacity: opacity),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
