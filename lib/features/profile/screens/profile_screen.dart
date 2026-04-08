import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../../core/theme/swaq_colors.dart';
import '../../../core/theme/swaq_spacing.dart';
import '../../../shared/widgets/swaq_button.dart';
import '../../../shared/widgets/swaq_card.dart';
import '../../../shared/widgets/swaq_page_background.dart';
import '../../../shared/widgets/swaq_shimmer.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/profile_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(profileProvider.notifier).load());
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileProvider);
    final profile = profileState.profile;
    final authState = ref.watch(authProvider);

    final initials = authState.userInitials;
    final name = authState.userName ?? 'My Profile';
    final email = authState.userEmail ?? '';

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SwaqPageBackground(
        topGlow: SwaqColors.accentPurple,
        bottomGlow: SwaqColors.accentGreen,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 140),
            child: Column(
              children: [
                SwaqCard(
                  gradient: SwaqGradients.elevatedGlass,
                  child: Column(
                    children: [
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              SwaqColors.accentGreen,
                              SwaqColors.accentBlue,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: SwaqShadows.glow(SwaqColors.accentGreen),
                        ),
                        child: Center(
                          child: Text(
                            initials,
                            style: Theme.of(context).textTheme.displayMedium
                                ?.copyWith(
                                  fontSize: 34,
                                  color: SwaqColors.bgPrimary,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        name,
                        style: Theme.of(
                          context,
                        ).textTheme.displayMedium?.copyWith(fontSize: 32),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        email,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SwaqSpacing.sectionGap),
                if (profileState.isLoading) ...[
                  const SwaqShimmerBox(
                    width: double.infinity,
                    height: 190,
                    borderRadius: 24,
                  ),
                  const SizedBox(height: 16),
                  const SwaqShimmerBox(
                    width: double.infinity,
                    height: 240,
                    borderRadius: 24,
                  ),
                  const SizedBox(height: 16),
                  const SwaqShimmerBox(
                    width: double.infinity,
                    height: 250,
                    borderRadius: 24,
                  ),
                ] else if (profile != null) ...[
                  SwaqCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _ProfileKpi(
                                label: 'BMI',
                                value: profile.bmi.toStringAsFixed(1),
                                detail: profile.bmiCategory,
                                color: profile.bmi < 25
                                    ? SwaqColors.success
                                    : SwaqColors.warning,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _ProfileKpi(
                                label: 'Goal',
                                value: profile.goalLabel,
                                detail: 'Target mode',
                                color: SwaqColors.accentBlue,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwaqCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Body stats',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 18),
                        _StatRow(
                          icon: LucideIcons.ruler,
                          label: 'Height',
                          value: '${profile.heightCm.toInt()} cm',
                        ),
                        _StatRow(
                          icon: LucideIcons.scale,
                          label: 'Weight',
                          value: '${profile.weightKg.toInt()} kg',
                        ),
                        _StatRow(
                          icon: LucideIcons.calendar,
                          label: 'Age',
                          value: '${profile.age} years',
                        ),
                        _StatRow(
                          icon: LucideIcons.activity,
                          label: 'Activity',
                          value: profile.activityLabel,
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwaqCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily targets',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 18),
                        _StatRow(
                          icon: LucideIcons.flame,
                          label: 'Calories',
                          value: '${profile.dailyCalorieTarget} cal',
                          valueColor: SwaqColors.calories,
                        ),
                        _StatRow(
                          icon: LucideIcons.dumbbell,
                          label: 'Protein',
                          value: '${profile.dailyProteinTargetG}g',
                          valueColor: SwaqColors.protein,
                        ),
                        _StatRow(
                          icon: LucideIcons.wheat,
                          label: 'Carbs',
                          value: '${profile.dailyCarbTargetG}g',
                          valueColor: SwaqColors.carbs,
                        ),
                        _StatRow(
                          icon: LucideIcons.droplets,
                          label: 'Fat',
                          value: '${profile.dailyFatTargetG}g',
                          valueColor: SwaqColors.fat,
                          isLast: true,
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  SwaqCard(
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: SwaqDecorations.softFill(
                            color: SwaqColors.accentBlue,
                          ),
                          child: const Icon(
                            LucideIcons.user,
                            size: 26,
                            color: SwaqColors.accentBlue,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Complete your profile to unlock tailored targets.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: SwaqSpacing.sectionGap),
                SwaqPrimaryButton(
                  label: 'Edit Profile',
                  onPressed: () => context.go('/profile/edit'),
                  icon: LucideIcons.edit2,
                ),
                const SizedBox(height: 12),
                SwaqOutlinedButton(
                  label: 'Sign Out',
                  onPressed: () async {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) context.go('/login');
                  },
                  icon: LucideIcons.logOut,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileKpi extends StatelessWidget {
  const _ProfileKpi({
    required this.label,
    required this.value,
    required this.detail,
    required this.color,
  });

  final String label;
  final String value;
  final String detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: SwaqDecorations.softFill(color: color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: color),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 24,
              color: SwaqColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(detail, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor = SwaqColors.textPrimary,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: SwaqColors.glassWhite,
                borderRadius: BorderRadius.circular(SwaqRadii.md),
              ),
              child: Icon(icon, size: 18, color: SwaqColors.textSecondary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ),
            Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: valueColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (!isLast) ...[
          const SizedBox(height: 14),
          const Divider(height: 1, color: SwaqColors.glassBorder),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}
