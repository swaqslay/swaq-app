import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/swaq_colors.dart';
import '../../../shared/models/meal_model.dart';
import '../../../shared/models/nutrition_model.dart';
import '../../../shared/widgets/swaq_button.dart';
import '../../../shared/widgets/swaq_card.dart';
import '../../../shared/widgets/swaq_page_background.dart';
import '../../../shared/widgets/swaq_progress_bar.dart';
import '../providers/scan_provider.dart';

enum _ResultsTab { items, nutrients }

class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key});

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  static const _nutrientLabels = {
    'vitamin_a': 'Vitamin A',
    'vitamin_b6': 'Vitamin B6',
    'vitamin_b12': 'Vitamin B12',
    'vitamin_c': 'Vitamin C',
    'vitamin_d': 'Vitamin D',
    'vitamin_e': 'Vitamin E',
    'folate': 'Folate',
    'calcium': 'Calcium',
    'iron': 'Iron',
    'magnesium': 'Magnesium',
    'potassium': 'Potassium',
    'sodium': 'Sodium',
    'zinc': 'Zinc',
  };

  static const _nutrientColors = {
    'vitamin_c': SwaqColors.accentGreen,
    'vitamin_a': SwaqColors.accentOrange,
    'vitamin_b6': SwaqColors.accentCyan,
    'vitamin_b12': SwaqColors.accentPink,
    'vitamin_d': SwaqColors.accentYellow,
    'vitamin_e': SwaqColors.accentTeal,
    'folate': SwaqColors.accentBlue,
    'iron': SwaqColors.accentPink,
    'calcium': SwaqColors.accentCyan,
    'magnesium': SwaqColors.accentTeal,
    'potassium': SwaqColors.accentBlue,
    'sodium': SwaqColors.accentOrange,
    'zinc': SwaqColors.accentPurple,
  };

  _ResultsTab _activeTab = _ResultsTab.items;

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanProvider);

    if (scanState.restoring || scanState.isScanning) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SwaqPageBackground(
          topGlow: SwaqColors.accentBlue,
          bottomGlow: SwaqColors.accentGreen,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SwaqCard(
                gradient: SwaqGradients.elevatedGlass,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 56,
                      height: 56,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: SwaqColors.accentGreen,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Analyzing your meal...',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Swaq AI is identifying items and estimating full nutrition.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final meal = scanState.displayedMeal;
    if (meal == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SwaqPageBackground(
          topGlow: SwaqColors.accentPink,
          bottomGlow: SwaqColors.accentBlue,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SwaqCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: SwaqDecorations.softFill(
                        color: SwaqColors.danger,
                      ),
                      child: const Icon(
                        LucideIcons.alertCircle,
                        color: SwaqColors.danger,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      scanState.error ?? 'No results available',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    SwaqOutlinedButton(
                      label: 'Try Again',
                      onPressed: () => context.go('/scan'),
                      icon: LucideIcons.refreshCw,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final topNutrients =
        [...meal.vitaminsSummary.entries, ...meal.mineralsSummary.entries]
          ..sort((a, b) {
            final diff = b.value.dvPercent.compareTo(a.value.dvPercent);
            if (diff != 0) return diff;
            return b.value.amount.compareTo(a.value.amount);
          });

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SwaqPageBackground(
        topGlow: SwaqColors.accentBlue,
        bottomGlow: SwaqColors.accentGreen,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              pinned: true,
              leading: IconButton(
                icon: const Icon(LucideIcons.arrowLeft),
                onPressed: () {
                  ref.read(scanProvider.notifier).reset();
                  context.go('/scan');
                },
              ),
              title: const Text('Scan results'),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _HeroCard(
                    meal: meal,
                    localImage: scanState.displayedImageFile,
                    imageUrl: _absoluteImageUrl(meal.imageUrl),
                  ),
                  const SizedBox(height: 16),
                  _OverviewCard(meal: meal),
                  if (meal.recommendations.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _RecommendationsCard(recommendations: meal.recommendations),
                  ],
                  if (topNutrients.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Top nutrient signals',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 124,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: topNutrients.length.clamp(0, 6),
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final entry = topNutrients[index];
                          return _HighlightCard(
                            label: _labelForNutrient(entry.key),
                            detail: entry.value,
                            color: _colorForNutrient(entry.key),
                          );
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _TabButton(
                          label: 'Food breakdown',
                          active: _activeTab == _ResultsTab.items,
                          onTap: () {
                            setState(() => _activeTab = _ResultsTab.items);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _TabButton(
                          label: 'Micronutrients',
                          active: _activeTab == _ResultsTab.nutrients,
                          onTap: () {
                            setState(() => _activeTab = _ResultsTab.nutrients);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: _activeTab == _ResultsTab.items
                        ? Column(
                            key: const ValueKey('items'),
                            children: meal.foodItems
                                .map(
                                  (item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _FoodItemCard(
                                      item: item,
                                      labelFor: _labelForNutrient,
                                      colorFor: _colorForNutrient,
                                    ),
                                  ),
                                )
                                .toList(),
                          )
                        : Column(
                            key: const ValueKey('nutrients'),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (meal.vitaminsSummary.isNotEmpty) ...[
                                Text(
                                  'Vitamins',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 12),
                                _NutrientGrid(
                                  nutrients: meal.vitaminsSummary,
                                  labelFor: _labelForNutrient,
                                  colorFor: _colorForNutrient,
                                ),
                              ],
                              if (meal.vitaminsSummary.isNotEmpty &&
                                  meal.mineralsSummary.isNotEmpty)
                                const SizedBox(height: 20),
                              if (meal.mineralsSummary.isNotEmpty) ...[
                                Text(
                                  'Minerals',
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                const SizedBox(height: 12),
                                _NutrientGrid(
                                  nutrients: meal.mineralsSummary,
                                  labelFor: _labelForNutrient,
                                  colorFor: _colorForNutrient,
                                ),
                              ],
                            ],
                          ),
                  ),
                  const SizedBox(height: 20),
                  SwaqPrimaryButton(
                    label: 'Done',
                    onPressed: () {
                      ref.read(scanProvider.notifier).reset();
                      context.go('/home');
                    },
                    icon: LucideIcons.check,
                  ),
                  const SizedBox(height: 12),
                  SwaqOutlinedButton(
                    label: 'Scan another meal',
                    onPressed: () {
                      ref.read(scanProvider.notifier).reset();
                      context.go('/scan');
                    },
                    icon: LucideIcons.refreshCw,
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _absoluteImageUrl(String? rawUrl) {
    if (rawUrl == null || rawUrl.isEmpty) return null;
    final uri = Uri.tryParse(rawUrl);
    if (uri == null || !uri.hasScheme) return null;
    return rawUrl;
  }

  String _labelForNutrient(String name) {
    return _nutrientLabels[name] ??
        name
            .split('_')
            .map((part) => part[0].toUpperCase() + part.substring(1))
            .join(' ');
  }

  Color _colorForNutrient(String name) {
    return _nutrientColors[name] ?? SwaqColors.accentGreen;
  }
}

String _formatValue(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(1);
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.meal,
    required this.localImage,
    required this.imageUrl,
  });

  final MealModel meal;
  final File? localImage;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: SizedBox(
        height: 280,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (localImage != null)
              Image.file(
                localImage!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _placeholder(),
              )
            else if (imageUrl != null)
              Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _placeholder(),
              )
            else
              _placeholder(),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      SwaqColors.bgPrimary.withValues(alpha: 0.2),
                      SwaqColors.bgPrimary.withValues(alpha: 0.84),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 18,
              left: 18,
              right: 18,
              child: Row(
                children: [
                  _HeroBadge(
                    icon: LucideIcons.utensils,
                    label: meal.mealTypeLabel,
                  ),
                  const SizedBox(width: 8),
                  _HeroBadge(
                    icon: LucideIcons.list,
                    label: '${meal.foodItemCount} items',
                  ),
                  const Spacer(),
                  _HeroBadge(
                    icon: LucideIcons.sparkles,
                    label: meal.aiProvider.toUpperCase(),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${meal.totalCalories.toInt()} cal',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: Colors.white,
                      fontSize: 36,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Analyzed at ${meal.formattedTime}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    meal.aiModel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: Colors.white60),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      decoration: const BoxDecoration(gradient: SwaqGradients.hero),
      child: const Center(
        child: Icon(
          LucideIcons.image,
          size: 52,
          color: SwaqColors.textTertiary,
        ),
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.meal});

  final MealModel meal;

  @override
  Widget build(BuildContext context) {
    final macroTotal =
        meal.totalProteinG +
        meal.totalCarbsG +
        meal.totalFatG +
        meal.totalFiberG;

    return SwaqCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('At a glance', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SummaryStat(
                  label: 'Protein',
                  value: _formatValue(meal.totalProteinG),
                  unit: 'g',
                  color: SwaqColors.protein,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryStat(
                  label: 'Carbs',
                  value: _formatValue(meal.totalCarbsG),
                  unit: 'g',
                  color: SwaqColors.carbs,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _SummaryStat(
                  label: 'Fat',
                  value: _formatValue(meal.totalFatG),
                  unit: 'g',
                  color: SwaqColors.fat,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryStat(
                  label: 'Fiber',
                  value: _formatValue(meal.totalFiberG),
                  unit: 'g',
                  color: SwaqColors.fiber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _MacroBar(
            label: 'Protein',
            grams: meal.totalProteinG,
            total: macroTotal,
            color: SwaqColors.protein,
          ),
          const SizedBox(height: 12),
          _MacroBar(
            label: 'Carbs',
            grams: meal.totalCarbsG,
            total: macroTotal,
            color: SwaqColors.carbs,
          ),
          const SizedBox(height: 12),
          _MacroBar(
            label: 'Fat',
            grams: meal.totalFatG,
            total: macroTotal,
            color: SwaqColors.fat,
          ),
        ],
      ),
    );
  }
}

class _RecommendationsCard extends StatelessWidget {
  const _RecommendationsCard({required this.recommendations});

  final List<String> recommendations;

  @override
  Widget build(BuildContext context) {
    return SwaqCard(
      gradient: SwaqGradients.elevatedGlass,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: SwaqDecorations.softFill(
                  color: SwaqColors.accentGreen,
                ),
                child: const Icon(
                  LucideIcons.sparkles,
                  size: 18,
                  color: SwaqColors.accentGreen,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'AI recommendations',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...recommendations.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 3),
                    child: Icon(
                      LucideIcons.arrowUpRight,
                      size: 14,
                      color: SwaqColors.accentGreen,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: SwaqColors.textPrimary,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.label,
    required this.detail,
    required this.color,
  });

  final String label;
  final NutrientDetail detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SwaqCard(
      width: 164,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: SwaqDecorations.softFill(color: color),
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: color),
            ),
          ),
          const Spacer(),
          Text(
            '${_formatValue(detail.amount)} ${detail.unit}',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(color: SwaqColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            '${detail.dvPercent.toStringAsFixed(0)}% DV',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: SwaqColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _FoodItemCard extends StatelessWidget {
  const _FoodItemCard({
    required this.item,
    required this.labelFor,
    required this.colorFor,
  });

  final MealFoodItem item;
  final String Function(String name) labelFor;
  final Color Function(String name) colorFor;

  @override
  Widget build(BuildContext context) {
    return SwaqCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          iconColor: SwaqColors.accentGreen,
          collapsedIconColor: SwaqColors.textSecondary,
          title: Text(
            item.name,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: SwaqColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${item.estimatedPortion} · ${_formatValue(item.estimatedWeightG)}g · ${item.confidencePercent}% confidence',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          trailing: Text(
            '${item.calories.toInt()} cal',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: SwaqColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MacroChip(
                  label: 'Protein',
                  value: '${_formatValue(item.proteinG)}g',
                  color: SwaqColors.protein,
                ),
                _MacroChip(
                  label: 'Carbs',
                  value: '${_formatValue(item.carbsG)}g',
                  color: SwaqColors.carbs,
                ),
                _MacroChip(
                  label: 'Fat',
                  value: '${_formatValue(item.fatG)}g',
                  color: SwaqColors.fat,
                ),
                _MacroChip(
                  label: 'Fiber',
                  value: '${_formatValue(item.fiberG)}g',
                  color: SwaqColors.fiber,
                ),
              ],
            ),
            if (item.vitamins.isNotEmpty) ...[
              const SizedBox(height: 16),
              _NutrientWrap(
                title: 'Vitamins',
                nutrients: item.vitamins,
                labelFor: labelFor,
                colorFor: colorFor,
              ),
            ],
            if (item.minerals.isNotEmpty) ...[
              const SizedBox(height: 16),
              _NutrientWrap(
                title: 'Minerals',
                nutrients: item.minerals,
                labelFor: labelFor,
                colorFor: colorFor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NutrientGrid extends StatelessWidget {
  const _NutrientGrid({
    required this.nutrients,
    required this.labelFor,
    required this.colorFor,
  });

  final Map<String, NutrientDetail> nutrients;
  final String Function(String name) labelFor;
  final Color Function(String name) colorFor;

  @override
  Widget build(BuildContext context) {
    final entries = nutrients.entries.toList()
      ..sort((a, b) => b.value.dvPercent.compareTo(a.value.dvPercent));

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final color = colorFor(entry.key);
        return SwaqCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: SwaqDecorations.softFill(color: color),
                child: Text(
                  labelFor(entry.key),
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: color),
                ),
              ),
              const Spacer(),
              Text(
                '${_formatValue(entry.value.amount)} ${entry.value.unit}',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: SwaqColors.textPrimary),
              ),
              const SizedBox(height: 6),
              Text(
                '${entry.value.dvPercent.toStringAsFixed(0)}% DV',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              SwaqProgressBar(
                value: (entry.value.dvPercent / 100).clamp(0.0, 1.0),
                height: 6,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NutrientWrap extends StatelessWidget {
  const _NutrientWrap({
    required this.title,
    required this.nutrients,
    required this.labelFor,
    required this.colorFor,
  });

  final String title;
  final Map<String, NutrientDetail> nutrients;
  final String Function(String name) labelFor;
  final Color Function(String name) colorFor;

  @override
  Widget build(BuildContext context) {
    final entries = nutrients.entries.toList()
      ..sort((a, b) => b.value.dvPercent.compareTo(a.value.dvPercent));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: entries
              .map(
                (entry) => _NutrientPill(
                  label: labelFor(entry.key),
                  detail: entry.value,
                  color: colorFor(entry.key),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(SwaqRadii.pill),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  final String label;
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SwaqColors.glassWhite,
        borderRadius: BorderRadius.circular(SwaqRadii.md),
        border: Border.all(color: SwaqColors.glassBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              text: value,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: color),
              children: [
                TextSpan(
                  text: ' $unit',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SwaqColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  const _MacroBar({
    required this.label,
    required this.grams,
    required this.total,
    required this.color,
  });

  final String label;
  final double grams;
  final double total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : (grams / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: Theme.of(context).textTheme.bodyMedium),
            const Spacer(),
            Text(
              '${_formatValue(grams)}g',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: SwaqColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 8),
        SwaqProgressBar(value: progress, height: 6),
      ],
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: active ? SwaqColors.accentGreen : SwaqColors.glassWhite,
          borderRadius: BorderRadius.circular(SwaqRadii.pill),
          border: Border.all(
            color: active ? SwaqColors.accentGreen : SwaqColors.glassBorder,
            width: 1,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: active ? SwaqColors.bgPrimary : SwaqColors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  const _MacroChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: SwaqDecorations.softFill(color: color),
      child: Text(
        '$label $value',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NutrientPill extends StatelessWidget {
  const _NutrientPill({
    required this.label,
    required this.detail,
    required this.color,
  });

  final String label;
  final NutrientDetail detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 132),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SwaqColors.glassWhite,
        borderRadius: BorderRadius.circular(SwaqRadii.md),
        border: Border.all(color: SwaqColors.glassBorder, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${_formatValue(detail.amount)} ${detail.unit}',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: SwaqColors.textPrimary),
          ),
          const SizedBox(height: 4),
          Text(
            '${detail.dvPercent.toStringAsFixed(0)}% DV',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: SwaqColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
