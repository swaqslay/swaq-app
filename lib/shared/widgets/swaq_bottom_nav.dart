import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../../core/theme/swaq_colors.dart';

class SwaqBottomNav extends StatelessWidget {
  const SwaqBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    _NavItem(icon: LucideIcons.home, label: 'Home'),
    _NavItem(icon: LucideIcons.camera, label: 'Scan'),
    _NavItem(icon: LucideIcons.barChart2, label: 'Stats'),
    _NavItem(icon: LucideIcons.user, label: 'Me'),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(SwaqRadii.xl),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: SwaqDecorations.glass(
                borderRadius: BorderRadius.circular(SwaqRadii.xl),
                gradient: SwaqGradients.elevatedGlass,
                boxShadow: SwaqShadows.floating,
              ),
              child: Row(
                children: List.generate(_items.length, (index) {
                  final item = _items[index];
                  final isActive = index == currentIndex;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onTap(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        height: 60,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: isActive
                              ? SwaqColors.glassWhite
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(SwaqRadii.md),
                          border: Border.all(
                            color: isActive
                                ? SwaqColors.glassStrong
                                : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              item.icon,
                              color: isActive
                                  ? SwaqColors.accentGreen
                                  : SwaqColors.textTertiary,
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 180),
                              opacity: isActive ? 1 : 0.78,
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isActive
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: isActive
                                      ? SwaqColors.textPrimary
                                      : SwaqColors.textTertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}
