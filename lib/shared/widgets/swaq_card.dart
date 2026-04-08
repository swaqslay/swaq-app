import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/swaq_colors.dart';
import '../../core/theme/swaq_spacing.dart';

class SwaqCard extends StatelessWidget {
  const SwaqCard({
    super.key,
    required this.child,
    this.padding,
    this.gradient,
    this.borderColor,
    this.borderRadius,
    this.onTap,
    this.height,
    this.width,
    this.blur = 24,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final LinearGradient? gradient;
  final Color? borderColor;
  final double? borderRadius;
  final VoidCallback? onTap;
  final double? height;
  final double? width;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? SwaqRadii.lg;
    final surface = _SwaqGlassSurface(
      height: height,
      width: width,
      blur: blur,
      padding: padding ?? const EdgeInsets.all(SwaqSpacing.cardPadding),
      borderRadius: radius,
      borderColor: borderColor,
      gradient: gradient,
      child: child,
    );

    if (onTap != null) {
      return _SwaqPressableSurface(
        onTap: onTap!,
        borderRadius: radius,
        child: surface,
      );
    }

    return surface;
  }
}

class SwaqTappableCard extends StatelessWidget {
  const SwaqTappableCard({
    super.key,
    required this.child,
    required this.onTap,
    this.padding,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback onTap;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    return SwaqCard(
      padding: padding,
      borderRadius: borderRadius,
      onTap: onTap,
      child: child,
    );
  }
}

class _SwaqGlassSurface extends StatelessWidget {
  const _SwaqGlassSurface({
    required this.child,
    required this.padding,
    required this.borderRadius,
    required this.blur,
    this.height,
    this.width,
    this.gradient,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;
  final double? height;
  final double? width;
  final LinearGradient? gradient;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          height: height,
          width: width,
          padding: padding,
          decoration: SwaqDecorations.glass(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: gradient,
            borderColor: borderColor,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _SwaqPressableSurface extends StatefulWidget {
  const _SwaqPressableSurface({
    required this.child,
    required this.onTap,
    required this.borderRadius,
  });

  final Widget child;
  final VoidCallback onTap;
  final double borderRadius;

  @override
  State<_SwaqPressableSurface> createState() => _SwaqPressableSurfaceState();
}

class _SwaqPressableSurfaceState extends State<_SwaqPressableSurface> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: _pressed ? 0.985 : 1,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: AnimatedSlide(
        offset: _pressed ? const Offset(0, 0.008) : Offset.zero,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutCubic,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            borderRadius: BorderRadius.circular(widget.borderRadius),
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
