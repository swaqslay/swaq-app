import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/swaq_colors.dart';
import '../../../core/theme/swaq_spacing.dart';
import '../../../shared/widgets/swaq_button.dart';
import '../../../shared/widgets/swaq_card.dart';
import '../../../shared/widgets/swaq_empty_state.dart';
import '../../../shared/widgets/swaq_page_background.dart';
import '../../../shared/widgets/swaq_shimmer.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/calorie_ring.dart';
import '../widgets/meal_card.dart';
import '../widgets/nutrient_card.dart';
import '../widgets/streak_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final String _greeting;
  late final String _formattedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final hour = now.hour;
    _greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    _formattedDate =
        '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';

    Future.microtask(() => ref.read(dashboardProvider.notifier).loadToday());
  }

  static const _nutrientConfig = {
    'vitamin_c': ('Vitamin C', SwaqColors.accentGreen),
    'iron': ('Iron', SwaqColors.accentPink),
    'calcium': ('Calcium', SwaqColors.accentCyan),
    'vitamin_b12': ('Vitamin B12', SwaqColors.accentPurple),
    'zinc': ('Zinc', SwaqColors.accentOrange),
    'magnesium': ('Magnesium', SwaqColors.accentTeal),
  };

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(dashboardProvider);
    final authState = ref.watch(authProvider);
    final userName = authState.userName ?? 'there';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SwaqPageBackground(
        topGlow: SwaqColors.accentBlue,
        bottomGlow: SwaqColors.accentGreen,
        child: RefreshIndicator(
          color: SwaqColors.accentGreen,
          backgroundColor: SwaqColors.bgCard,
          onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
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
                    _HeroHeader(
                      greeting: _greeting,
                      userName: userName,
                      formattedDate: _formattedDate,
                    ),
                    const SizedBox(height: SwaqSpacing.sectionGap),
                    if (state.isLoading)
                      const SwaqShimmerBox(
                        width: double.infinity,
                        height: 390,
                        borderRadius: 24,
                      )
                    else if (state.today != null)
                      CalorieRing(
                        consumed: state.today!.consumed.calories.toInt(),
                        target: state.today!.targets.calories,
                        proteinG: state.today!.consumed.proteinG,
                        carbsG: state.today!.consumed.carbsG,
                        fatG: state.today!.consumed.fatG,
                      )
                    else
                      _ErrorCard(
                        message: state.error ?? 'Could not load dashboard',
                      ),
                    const SizedBox(height: 20),
                    SwaqScanButton(onPressed: () => context.go('/scan')),
                    const SizedBox(height: SwaqSpacing.sectionGap),
                    _SectionHeader(
                      title: "Today's meals",
                      subtitle: 'All scans from your day so far',
                      onSeeAll: () => context.go('/stats'),
                    ),
                    const SizedBox(height: SwaqSpacing.md),
                    if (state.isLoading)
                      _shimmerGrid(2, aspectRatio: 1.05)
                    else if (state.today == null || state.today!.meals.isEmpty)
                      SwaqEmptyState(
                        icon: LucideIcons.utensils,
                        title: 'Your plate is still empty',
                        description:
                            'Scan your next meal to build today\'s timeline.',
                        ctaLabel: 'Scan a meal',
                        onCta: () => context.go('/scan'),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: SwaqSpacing.cardGap,
                              mainAxisSpacing: SwaqSpacing.cardGap,
                              childAspectRatio: 1.05,
                            ),
                        itemCount: state.today!.meals.length,
                        itemBuilder: (context, index) {
                          final meal = state.today!.meals[index];
                          return MealCard(
                            mealType: meal.mealTypeLabel,
                            calories: meal.totalCalories.toInt(),
                            time: meal.formattedTime,
                            imageUrl: meal.imageUrl,
                            onTap: () => context.go('/scan/results'),
                          );
                        },
                      ),
                    const SizedBox(height: SwaqSpacing.sectionGap),
                    const _SectionHeader(
                      title: 'Nutrition snapshot',
                      subtitle: 'A quick read on your micronutrient coverage',
                    ),
                    const SizedBox(height: SwaqSpacing.md),
                    if (state.isLoading)
                      _shimmerGrid(4, aspectRatio: 1.1)
                    else if (state.today != null) ...[
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: SwaqSpacing.cardGap,
                              mainAxisSpacing: SwaqSpacing.cardGap,
                              childAspectRatio: 1.08,
                            ),
                        itemCount: _nutrientConfig.length,
                        itemBuilder: (context, index) {
                          final entry = _nutrientConfig.entries.elementAt(
                            index,
                          );
                          final key = entry.key;
                          final label = entry.value.$1;
                          final color = entry.value.$2;
                          final vitamins = state.today!.consumed.vitamins;
                          final minerals = state.today!.consumed.minerals;
                          final percent = vitamins[key] ?? minerals[key] ?? 0.0;
                          return NutrientCard(
                            label: label,
                            percent: percent,
                            color: color,
                          );
                        },
                      ),
                      if (state.today!.recommendations.isNotEmpty) ...[
                        const SizedBox(height: SwaqSpacing.sectionGap),
                        const _SectionHeader(
                          title: 'AI recommendations',
                          subtitle:
                              'Small adjustments that can tighten the day',
                        ),
                        const SizedBox(height: SwaqSpacing.md),
                        ...state.today!.recommendations.map(
                          (recommendation) =>
                              _RecommendationTile(text: recommendation),
                        ),
                      ],
                    ],
                    const SizedBox(height: SwaqSpacing.sectionGap),
                    const _SectionHeader(
                      title: 'Weekly streak',
                      subtitle: 'Consistency builds better nutrition outcomes',
                    ),
                    const SizedBox(height: SwaqSpacing.md),
                    if (state.isLoading)
                      const SwaqShimmerBox(
                        width: double.infinity,
                        height: 220,
                        borderRadius: 24,
                      )
                    else if (state.today != null)
                      StreakCard(
                        currentStreak: state.today!.currentStreak,
                        longestStreak: state.today!.longestStreak,
                        weekActivity: state.today!.weekActivity,
                      ),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _shimmerGrid(int count, {required double aspectRatio}) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: SwaqSpacing.cardGap,
        mainAxisSpacing: SwaqSpacing.cardGap,
        childAspectRatio: aspectRatio,
      ),
      itemCount: count,
      itemBuilder: (_, __) => const SwaqShimmerBox(
        width: double.infinity,
        height: 150,
        borderRadius: 24,
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.greeting,
    required this.userName,
    required this.formattedDate,
  });

  final String greeting;
  final String userName;
  final String formattedDate;

  @override
  Widget build(BuildContext context) {
    return SwaqCard(
      padding: const EdgeInsets.all(24),
      gradient: SwaqGradients.elevatedGlass,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: SwaqColors.glassWhite,
              borderRadius: BorderRadius.circular(SwaqRadii.pill),
              border: Border.all(color: SwaqColors.glassBorder, width: 1),
            ),
            child: Text(
              formattedDate,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '$greeting, $userName',
            style: Theme.of(
              context,
            ).textTheme.displayMedium?.copyWith(fontSize: 34, height: 1.02),
          ),
          const SizedBox(height: 10),
          Text(
            'Your daily nutrition dashboard is ready. Scan, review, and keep the streak moving.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: SwaqColors.textSecondary,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.onSeeAll,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: SwaqColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        if (onSeeAll != null)
          TextButton(onPressed: onSeeAll, child: const Text('See all')),
      ],
    );
  }
}

class _RecommendationTile extends StatelessWidget {
  const _RecommendationTile({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SwaqCard(
        padding: const EdgeInsets.all(18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: SwaqDecorations.softFill(
                color: SwaqColors.accentPurple,
              ),
              child: const Icon(
                LucideIcons.sparkles,
                size: 18,
                color: SwaqColors.accentPurple,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                text,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(height: 1.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return SwaqCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: SwaqDecorations.softFill(color: SwaqColors.danger),
            child: const Icon(
              LucideIcons.alertCircle,
              color: SwaqColors.danger,
              size: 20,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
