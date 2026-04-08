import 'package:flutter/material.dart';

class SwaqColors {
  SwaqColors._();

  static const Color bgPrimary = Color(0xFF040A13);
  static const Color bgSecondary = Color(0xFF08111F);
  static const Color bgTertiary = Color(0xFF0E1A2E);
  static const Color bgCard = Color(0xCC131F31);
  static const Color bgCardHover = Color(0xE01A2940);
  static const Color bgOverlay = Color(0xE6091220);

  static const Color glassWhite = Color(0x12FFFFFF);
  static const Color glassBorder = Color(0x24FFFFFF);
  static const Color glassHighlight = Color(0x08FFFFFF);
  static const Color glassStrong = Color(0x3DFFFFFF);

  static const Color accentGreen = Color(0xFF98F5C1);
  static const Color accentTeal = Color(0xFF63D9D1);
  static const Color accentPink = Color(0xFFFF8DB1);
  static const Color accentYellow = Color(0xFFFFD978);
  static const Color accentPurple = Color(0xFFC2B5FF);
  static const Color accentOrange = Color(0xFFFFB67B);
  static const Color accentCyan = Color(0xFF7ED5FF);
  static const Color accentBlue = Color(0xFF94ABFF);

  static const Color success = Color(0xFF98F5C1);
  static const Color warning = Color(0xFFFFD978);
  static const Color danger = Color(0xFFFF8DA7);
  static const Color info = Color(0xFF8BCBFF);

  static const Color textPrimary = Color(0xFFF8FBFF);
  static const Color textSecondary = Color(0xFFB8C5DA);
  static const Color textTertiary = Color(0xFF7787A1);
  static const Color textDisabled = Color(0xFF48566D);

  static const Color protein = Color(0xFF8FF0B7);
  static const Color carbs = Color(0xFFFFD76E);
  static const Color fat = Color(0xFFFFB17A);
  static const Color fiber = Color(0xFF63D9D1);
  static const Color calories = Color(0xFFFF8DA7);

  static const Color ringOuter = Color(0xFFFF98B8);
  static const Color ringMiddle = Color(0xFFFFCC76);
  static const Color ringInner = Color(0xFF8EECC9);
}

class SwaqGradients {
  SwaqGradients._();

  static const LinearGradient background = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0A1627), Color(0xFF050B14), Color(0xFF0D1626)],
  );

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF162845), Color(0xFF0D1930), Color(0xFF08111F)],
  );

  static const LinearGradient cardGlass = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xE61A2940), Color(0xCC101B2B)],
  );

  static const LinearGradient elevatedGlass = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xF01F304B), Color(0xD9111C2F)],
  );

  static const LinearGradient scanButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFB8FFD6), Color(0xFF74E9D1)],
  );

  static const LinearGradient mutedButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x9916253A), Color(0xCC0F192A)],
  );

  static const SweepGradient calorieRing = SweepGradient(
    colors: [
      SwaqColors.ringOuter,
      SwaqColors.ringMiddle,
      SwaqColors.ringInner,
      SwaqColors.ringOuter,
    ],
  );

  static RadialGradient orb(Color color, {double opacity = 0.22}) {
    return RadialGradient(
      colors: [
        color.withValues(alpha: opacity),
        color.withValues(alpha: 0),
      ],
      stops: const [0, 1],
    );
  }

  static const RadialGradient accentGlow = RadialGradient(
    colors: [Color(0x3398F5C1), Color(0x00000000)],
  );
}

class SwaqRadii {
  SwaqRadii._();

  static const double sm = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 32;
  static const double pill = 999;
}

class SwaqShadows {
  SwaqShadows._();

  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x6602050C), blurRadius: 32, offset: Offset(0, 18)),
    BoxShadow(color: Color(0x14000000), blurRadius: 4, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x8002050C), blurRadius: 40, offset: Offset(0, 24)),
  ];

  static List<BoxShadow> glow(Color color) {
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.28),
        blurRadius: 28,
        spreadRadius: -8,
        offset: const Offset(0, 14),
      ),
      const BoxShadow(
        color: Color(0x6602050C),
        blurRadius: 24,
        offset: Offset(0, 16),
      ),
    ];
  }
}

class SwaqDecorations {
  SwaqDecorations._();

  static BoxDecoration glass({
    BorderRadius? borderRadius,
    Gradient? gradient,
    Color? borderColor,
    List<BoxShadow>? boxShadow,
  }) {
    return BoxDecoration(
      gradient: gradient ?? SwaqGradients.cardGlass,
      borderRadius: borderRadius ?? BorderRadius.circular(SwaqRadii.lg),
      border: Border.all(
        color: borderColor ?? SwaqColors.glassBorder,
        width: 1,
      ),
      boxShadow: boxShadow ?? SwaqShadows.card,
    );
  }

  static BoxDecoration softFill({
    required Color color,
    BorderRadius? borderRadius,
  }) {
    return BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: borderRadius ?? BorderRadius.circular(SwaqRadii.md),
      border: Border.all(color: color.withValues(alpha: 0.24), width: 1),
    );
  }
}
