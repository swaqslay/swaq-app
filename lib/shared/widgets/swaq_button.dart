import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/swaq_colors.dart';

class SwaqPrimaryButton extends StatefulWidget {
  const SwaqPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;

  @override
  State<SwaqPrimaryButton> createState() => _SwaqPrimaryButtonState();
}

class _SwaqPrimaryButtonState extends State<SwaqPrimaryButton> {
  @override
  Widget build(BuildContext context) {
    return _AnimatedButtonShell(
      label: widget.label,
      onPressed: widget.onPressed,
      icon: widget.icon,
      isLoading: widget.isLoading,
      gradient: SwaqGradients.scanButton,
      foregroundColor: SwaqColors.bgPrimary,
      shadowColor: SwaqColors.accentGreen,
    );
  }
}

class SwaqScanButton extends StatefulWidget {
  const SwaqScanButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<SwaqScanButton> createState() => _SwaqScanButtonState();
}

class _SwaqScanButtonState extends State<SwaqScanButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, child) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 240),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SwaqRadii.pill),
            boxShadow: [
              BoxShadow(
                color: SwaqColors.accentGreen.withValues(
                  alpha: 0.18 + (0.16 * _pulse.value),
                ),
                blurRadius: 22 + (8 * _pulse.value),
                spreadRadius: -10 + (3 * _pulse.value),
                offset: const Offset(0, 18),
              ),
            ],
          ),
          child: child,
        );
      },
      child: _AnimatedButtonShell(
        label: 'Scan Your Meal',
        icon: LucideIcons.camera,
        onPressed: widget.onPressed,
        gradient: SwaqGradients.scanButton,
        foregroundColor: SwaqColors.bgPrimary,
        shadowColor: SwaqColors.accentGreen,
      ),
    );
  }
}

class SwaqOutlinedButton extends StatelessWidget {
  const SwaqOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return _AnimatedButtonShell(
      label: label,
      icon: icon,
      onPressed: onPressed,
      foregroundColor: SwaqColors.textPrimary,
      shadowColor: SwaqColors.accentBlue,
      gradient: SwaqGradients.mutedButton,
      borderColor: SwaqColors.glassBorder,
      isOutlined: true,
    );
  }
}

class _AnimatedButtonShell extends StatefulWidget {
  const _AnimatedButtonShell({
    required this.label,
    required this.onPressed,
    required this.gradient,
    required this.foregroundColor,
    required this.shadowColor,
    this.icon,
    this.isLoading = false,
    this.borderColor,
    this.isOutlined = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final Gradient gradient;
  final Color foregroundColor;
  final Color shadowColor;
  final Color? borderColor;
  final bool isOutlined;

  @override
  State<_AnimatedButtonShell> createState() => _AnimatedButtonShellState();
}

class _AnimatedButtonShellState extends State<_AnimatedButtonShell> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 180),
      opacity: _enabled ? 1 : 0.56,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        scale: _pressed ? 0.985 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 56,
          decoration: BoxDecoration(
            gradient: widget.gradient,
            borderRadius: BorderRadius.circular(SwaqRadii.pill),
            border: Border.all(
              color: widget.borderColor ?? Colors.transparent,
              width: 1,
            ),
            boxShadow: widget.isOutlined
                ? SwaqShadows.floating
                : SwaqShadows.glow(widget.shadowColor),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: !_enabled
                  ? null
                  : () {
                      HapticFeedback.lightImpact();
                      widget.onPressed?.call();
                    },
              onTapDown: (_) => _setPressed(true),
              onTapUp: (_) => _setPressed(false),
              onTapCancel: () => _setPressed(false),
              borderRadius: BorderRadius.circular(SwaqRadii.pill),
              splashFactory: NoSplash.splashFactory,
              highlightColor: Colors.transparent,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: widget.isLoading
                      ? SizedBox(
                          key: const ValueKey('loader'),
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: widget.foregroundColor,
                            strokeWidth: 2.3,
                          ),
                        )
                      : Row(
                          key: const ValueKey('content'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (widget.icon != null) ...[
                              Icon(
                                widget.icon,
                                color: widget.foregroundColor,
                                size: 18,
                              ),
                              const SizedBox(width: 10),
                            ],
                            Text(
                              widget.label,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(color: widget.foregroundColor),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
