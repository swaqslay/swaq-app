import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/theme/swaq_colors.dart';
import '../../../shared/widgets/swaq_card.dart';

class CalorieRing extends StatefulWidget {
  const CalorieRing({
    super.key,
    required this.consumed,
    required this.target,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });

  final int consumed;
  final int target;
  final double proteinG;
  final double carbsG;
  final double fatG;

  @override
  State<CalorieRing> createState() => _CalorieRingState();
}

class _CalorieRingState extends State<CalorieRing>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _progress;

  double get _ratio => widget.target > 0
      ? (widget.consumed / widget.target).clamp(0.0, 1.0)
      : 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _buildAnimation();
    _controller.forward();
  }

  @override
  void didUpdateWidget(CalorieRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.consumed != widget.consumed ||
        oldWidget.target != widget.target) {
      _buildAnimation();
      _controller.forward(from: 0);
    }
  }

  void _buildAnimation() {
    _progress = Tween<double>(
      begin: 0,
      end: _ratio,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat('#,###');

    return SwaqCard(
      gradient: SwaqGradients.elevatedGlass,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Daily energy',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: SwaqDecorations.softFill(
                  color: SwaqColors.accentBlue,
                ),
                child: Text(
                  '${(_ratio * 100).round()}% target',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: SwaqColors.accentBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          AnimatedBuilder(
            animation: _progress,
            builder: (context, _) {
              return Center(
                child: SizedBox(
                  width: 224,
                  height: 224,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: const Size(224, 224),
                        painter: _RingPainter(progress: _progress.value),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            formatter.format(widget.consumed),
                            style: Theme.of(context).textTheme.displayMedium
                                ?.copyWith(fontSize: 48, letterSpacing: -2),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'calories consumed',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: SwaqColors.glassWhite,
                              borderRadius: BorderRadius.circular(
                                SwaqRadii.pill,
                              ),
                              border: Border.all(
                                color: SwaqColors.glassBorder,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'Goal ${formatter.format(widget.target)} cal',
                              style: Theme.of(context).textTheme.labelMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _MacroPill(
                  label: 'Protein',
                  value: widget.proteinG,
                  color: SwaqColors.protein,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MacroPill(
                  label: 'Carbs',
                  value: widget.carbsG,
                  color: SwaqColors.carbs,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MacroPill(
                  label: 'Fat',
                  value: widget.fatG,
                  color: SwaqColors.fat,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 14;
    const strokeWidth = 14.0;

    final trackPaint = Paint()
      ..color = SwaqColors.glassWhite
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final progressPaint = Paint()
      ..shader = SwaqGradients.calorieRing.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      2 * pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _MacroPill extends StatelessWidget {
  const _MacroPill({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: SwaqDecorations.softFill(color: color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${value.toStringAsFixed(0)}g',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: color),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: SwaqColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
