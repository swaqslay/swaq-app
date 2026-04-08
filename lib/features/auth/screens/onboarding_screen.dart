import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/swaq_colors.dart';
import '../../../shared/widgets/swaq_button.dart';
import '../../../shared/widgets/swaq_card.dart';
import '../../../shared/widgets/swaq_page_background.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    _OnboardingPage(
      icon: LucideIcons.camera,
      title: 'Snap Your Meal',
      subtitle: 'Turn any plate into precise nutrition intelligence.',
      accentColor: SwaqColors.accentGreen,
      description:
          'Capture breakfast, lunch, dinner, or a snack and let Swaq map the meal instantly.',
    ),
    _OnboardingPage(
      icon: LucideIcons.pieChart,
      title: 'See What Matters',
      subtitle: 'Calories, macros, vitamins, and minerals in one clean view.',
      accentColor: SwaqColors.accentBlue,
      description:
          'Track more than calories with rich micronutrient insight and confidence-backed analysis.',
    ),
    _OnboardingPage(
      icon: LucideIcons.trendingUp,
      title: 'Build Daily Momentum',
      subtitle:
          'Set targets, scan consistently, and keep your nutrition streak alive.',
      accentColor: SwaqColors.accentYellow,
      description:
          'Swaq keeps your routine focused with clear progress signals and recommendations.',
    ),
  ];

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.onboardingKey, true);
    if (mounted) context.go('/login');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = _pages[_page];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SwaqPageBackground(
        topGlow: currentPage.accentColor,
        bottomGlow: SwaqColors.accentBlue,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: SwaqColors.glassWhite,
                        borderRadius: BorderRadius.circular(SwaqRadii.pill),
                        border: Border.all(
                          color: SwaqColors.glassBorder,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '0${_page + 1}/0${_pages.length}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    const Spacer(),
                    TextButton(onPressed: _finish, child: const Text('Skip')),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    onPageChanged: (index) => setState(() => _page = index),
                    itemCount: _pages.length,
                    itemBuilder: (context, index) {
                      return _OnboardingPageWidget(page: _pages[index]);
                    },
                  ),
                ),
                SwaqCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_pages.length, (index) {
                          final isActive = index == _page;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: isActive ? 28 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? currentPage.accentColor
                                  : SwaqColors.glassStrong,
                              borderRadius: BorderRadius.circular(99),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 24),
                      SwaqPrimaryButton(
                        label: _page == _pages.length - 1
                            ? 'Get Started'
                            : 'Next',
                        onPressed: _page == _pages.length - 1
                            ? _finish
                            : () {
                                _controller.nextPage(
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeOutCubic,
                                );
                              },
                        icon: LucideIcons.arrowRight,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final String description;
}

class _OnboardingPageWidget extends StatelessWidget {
  const _OnboardingPageWidget({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SwaqCard(
        gradient: SwaqGradients.elevatedGlass,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              width: 144,
              height: 144,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    page.accentColor.withValues(alpha: 0.34),
                    page.accentColor.withValues(alpha: 0.08),
                  ],
                ),
                shape: BoxShape.circle,
                border: Border.all(
                  color: page.accentColor.withValues(alpha: 0.18),
                  width: 1,
                ),
              ),
              child: Icon(page.icon, size: 62, color: page.accentColor),
            ),
            const SizedBox(height: 32),
            Text(
              'Nutrition intelligence',
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: page.accentColor),
            ),
            const SizedBox(height: 12),
            Text(
              page.title,
              style: Theme.of(
                context,
              ).textTheme.displayMedium?.copyWith(fontSize: 34, height: 1.04),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              page.subtitle,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: SwaqColors.textPrimary,
                height: 1.45,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              page.description,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.7),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
