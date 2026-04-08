import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/swaq_colors.dart';
import '../../../core/theme/swaq_spacing.dart';
import '../../../shared/widgets/swaq_card.dart';
import '../../../shared/widgets/swaq_page_background.dart';
import '../../../shared/widgets/swaq_progress_bar.dart';
import '../../../shared/widgets/swaq_shimmer.dart';
import '../providers/stats_provider.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int _selectedPeriod = 0;

  static const _periods = ['Weekly'];

  static const _nutrientDisplayNames = {
    'vitamin_a': 'Vitamin A',
    'vitamin_b6': 'Vitamin B6',
    'vitamin_b12': 'Vitamin B12',
    'vitamin_c': 'Vitamin C',
    'vitamin_d': 'Vitamin D',
    'folate': 'Folate',
    'calcium': 'Calcium',
    'iron': 'Iron',
    'magnesium': 'Magnesium',
    'potassium': 'Potassium',
    'sodium': 'Sodium',
    'zinc': 'Zinc',
  };

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(statsProvider.notifier).load());
  }

  Color _colorForPercent(double percent) {
    if (percent >= 80) return SwaqColors.success;
    if (percent >= 50) return SwaqColors.warning;
    return SwaqColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(statsProvider);
    final weekly = state.weekly;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SwaqPageBackground(
        topGlow: SwaqColors.accentBlue,
        bottomGlow: SwaqColors.accentPurple,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  SwaqSpacing.screenPadding,
                  SwaqSpacing.lg,
                  SwaqSpacing.screenPadding,
                  120,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Text(
                      'Stats',
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'A clean weekly read on calories, macros, and micronutrients.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: SwaqColors.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 8,
                      children: List.generate(_periods.length, (index) {
                        final isSelected = index == _selectedPeriod;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedPeriod = index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? SwaqColors.accentBlue
                                  : SwaqColors.glassWhite,
                              borderRadius: BorderRadius.circular(
                                SwaqRadii.pill,
                              ),
                              border: Border.all(
                                color: isSelected
                                    ? SwaqColors.accentBlue
                                    : SwaqColors.glassBorder,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              _periods[index],
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: isSelected
                                        ? SwaqColors.bgPrimary
                                        : SwaqColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: SwaqSpacing.sectionGap),
                    if (state.isLoading) ...[
                      const SwaqShimmerBox(
                        width: double.infinity,
                        height: 260,
                        borderRadius: 24,
                      ),
                      const SizedBox(height: 16),
                      const SwaqShimmerBox(
                        width: double.infinity,
                        height: 260,
                        borderRadius: 24,
                      ),
                      const SizedBox(height: 16),
                      const SwaqShimmerBox(
                        width: double.infinity,
                        height: 320,
                        borderRadius: 24,
                      ),
                    ] else if (weekly != null) ...[
                      SwaqCard(
                        gradient: SwaqGradients.elevatedGlass,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Calorie trend',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'A seven-day view of intake momentum.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              height: 180,
                              child: LineChart(
                                LineChartData(
                                  gridData: FlGridData(
                                    show: true,
                                    drawVerticalLine: false,
                                    horizontalInterval: 500,
                                    getDrawingHorizontalLine: (_) {
                                      return FlLine(
                                        color: SwaqColors.glassBorder,
                                        strokeWidth: 1,
                                      );
                                    },
                                  ),
                                  titlesData: FlTitlesData(
                                    leftTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    rightTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    topTitles: const AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        reservedSize: 24,
                                        getTitlesWidget: (value, meta) {
                                          final index = value.toInt();
                                          if (index < 0 ||
                                              index >=
                                                  weekly.dayLabels.length) {
                                            return const SizedBox();
                                          }
                                          return Text(
                                            weekly.dayLabels[index],
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodySmall,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  borderData: FlBorderData(show: false),
                                  lineBarsData: [
                                    LineChartBarData(
                                      spots: List.generate(
                                        weekly.dailyCalories.length,
                                        (index) => FlSpot(
                                          index.toDouble(),
                                          weekly.dailyCalories[index],
                                        ),
                                      ),
                                      isCurved: true,
                                      gradient: const LinearGradient(
                                        colors: [
                                          SwaqColors.accentGreen,
                                          SwaqColors.accentBlue,
                                        ],
                                      ),
                                      barWidth: 3,
                                      dotData: const FlDotData(show: false),
                                      belowBarData: BarAreaData(
                                        show: true,
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            SwaqColors.accentGreen.withValues(
                                              alpha: 0.24,
                                            ),
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                  minY: 0,
                                  maxY: weekly.dailyCalories.isEmpty
                                      ? 3000
                                      : weekly.dailyCalories.reduce(
                                              (a, b) => a > b ? a : b,
                                            ) *
                                            1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: SwaqSpacing.sectionGap),
                      SwaqCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Macro balance',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Average weekly split across protein, carbs, and fat.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 24),
                            _MacroDonut(
                              proteinG: weekly.avgProteinG,
                              carbsG: weekly.avgCarbsG,
                              fatG: weekly.avgFatG,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: SwaqSpacing.sectionGap),
                      SwaqCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Micronutrient coverage',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'How well your weekly scans cover essential vitamins and minerals.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 24),
                            ...() {
                              final heatmap = state.nutrientHeatmap ?? {};
                              final entries = heatmap.entries
                                  .where(
                                    (entry) => _nutrientDisplayNames
                                        .containsKey(entry.key),
                                  )
                                  .toList();
                              if (entries.isEmpty) {
                                return [
                                  Text(
                                    'No micronutrient data yet. Start scanning meals.',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ];
                              }

                              return entries.map((entry) {
                                final label =
                                    _nutrientDisplayNames[entry.key] ??
                                    entry.key;
                                final percent = entry.value;
                                final color = _colorForPercent(percent);
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              label,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodyMedium
                                                  ?.copyWith(
                                                    color:
                                                        SwaqColors.textPrimary,
                                                  ),
                                            ),
                                          ),
                                          Text(
                                            '${percent.toInt()}%',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: color,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      SwaqProgressBar(
                                        value: (percent / 100).clamp(0.0, 1.0),
                                        height: 6,
                                      ),
                                    ],
                                  ),
                                );
                              }).toList();
                            }(),
                          ],
                        ),
                      ),
                    ] else if (state.error != null) ...[
                      SwaqCard(
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: SwaqDecorations.softFill(
                                color: SwaqColors.danger,
                              ),
                              child: const Icon(
                                LucideIcons.alertCircle,
                                color: SwaqColors.danger,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                state.error!,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MacroDonut extends StatelessWidget {
  const _MacroDonut({
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
  });

  final double proteinG;
  final double carbsG;
  final double fatG;

  @override
  Widget build(BuildContext context) {
    final total = proteinG + carbsG + fatG;
    if (total == 0) {
      return Text(
        'No macro data yet',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    final proteinPct = (proteinG / total * 100).round();
    final carbsPct = (carbsG / total * 100).round();
    final fatPct = 100 - proteinPct - carbsPct;

    return Column(
      children: [
        SizedBox(
          width: 180,
          height: 180,
          child: PieChart(
            PieChartData(
              sectionsSpace: 4,
              centerSpaceRadius: 52,
              sections: [
                PieChartSectionData(
                  value: proteinG,
                  color: SwaqColors.protein,
                  title: '$proteinPct%',
                  titleStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SwaqColors.bgPrimary,
                  ),
                  radius: 34,
                ),
                PieChartSectionData(
                  value: carbsG,
                  color: SwaqColors.carbs,
                  title: '$carbsPct%',
                  titleStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SwaqColors.bgPrimary,
                  ),
                  radius: 34,
                ),
                PieChartSectionData(
                  value: fatG,
                  color: SwaqColors.fat,
                  title: '$fatPct%',
                  titleStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: SwaqColors.bgPrimary,
                  ),
                  radius: 34,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        _MacroLegend(
          color: SwaqColors.protein,
          label: 'Protein',
          percent: proteinPct,
        ),
        const SizedBox(height: 10),
        _MacroLegend(
          color: SwaqColors.carbs,
          label: 'Carbs',
          percent: carbsPct,
        ),
        const SizedBox(height: 10),
        _MacroLegend(color: SwaqColors.fat, label: 'Fat', percent: fatPct),
      ],
    );
  }
}

class _MacroLegend extends StatelessWidget {
  const _MacroLegend({
    required this.color,
    required this.label,
    required this.percent,
  });

  final Color color;
  final String label;
  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: SwaqDecorations.softFill(color: color),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: SwaqColors.textPrimary),
            ),
          ),
          Text(
            '$percent%',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
