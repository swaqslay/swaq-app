# CLAUDE.md — Swaq Flutter App Design System

> **This file defines the COMPLETE visual identity, UI/UX patterns, and design system for the Swaq Flutter mobile app.**
> Read this ENTIRE file before writing any Flutter code. Every design decision is intentional.
> **DO NOT write generic Material Design. Swaq has its own dark luxury aesthetic.**

---

## 1. DESIGN PHILOSOPHY

### Brand Identity

**Swaq** = Swagger + Smart eating. The app should feel like a **premium health companion** — not a clinical calorie counter. Think: if a luxury streetwear brand made a nutrition app.

**Tagline**: "Snap. Swaq. Slay."

### Design Pillars

1. **Dark Luxury**: Deep black backgrounds with glowing accents. The app feels like it belongs on an AMOLED screen at midnight.
2. **Glassmorphic Depth**: Cards float above the background with frosted glass effects, soft borders, and subtle transparency. Nothing is flat.
3. **Data-Forward**: Big bold numbers are the hero. The user should see their calories, protein, and progress INSTANTLY — not buried under menus.
4. **Effortless**: One-thumb operation. The most important action (snap a photo) is always 1 tap away. Minimal text, maximum visual communication.
5. **Alive**: Subtle animations, glowing pulses, and smooth transitions make the app feel responsive and living — not a static spreadsheet.

### Design Anti-Patterns — NEVER Do These

- ❌ White backgrounds or light themes (the app is DARK ONLY for v1)
- ❌ Flat Material Design cards with elevation shadows
- ❌ Generic blue/purple gradient buttons
- ❌ Dense text-heavy layouts — if you're writing paragraphs, you're doing it wrong
- ❌ Sharp 90° corners on cards — everything has generous border radius
- ❌ Default Material Design AppBar with leading/trailing icons
- ❌ Default Flutter BottomNavigationBar without customization
- ❌ System fonts or generic sans-serif — we use specific typography
- ❌ Solid opaque colored cards — cards should always have transparency/glass effect
- ❌ Cluttered screens — embrace negative space, let the design breathe

---

## 2. COLOR SYSTEM

### Extracted from Reference + Brand

```dart
// ═══════════════════════════════════════════════
// SWAQ COLOR SYSTEM
// ═══════════════════════════════════════════════

class SwaqColors {
  // ── Background Layers (darkest to lightest) ──
  static const Color bgPrimary     = Color(0xFF000000);  // Pure black — main scaffold
  static const Color bgSecondary   = Color(0xFF0A0E14);  // Near-black with blue undertone — screen bg
  static const Color bgTertiary    = Color(0xFF111820);  // Card base layer
  static const Color bgCard        = Color(0xFF1A1F2B);  // Glassmorphic card fill (use with opacity 0.4-0.6)
  static const Color bgCardHover   = Color(0xFF222938);  // Card pressed/active state

  // ── Glass Effect ──
  static const Color glassWhite    = Color(0x1AFFFFFF);  // 10% white — glass overlay
  static const Color glassBorder   = Color(0x33FFFFFF);  // 20% white — card borders
  static const Color glassHighlight= Color(0x0DFFFFFF);  // 5% white — subtle inner glow

  // ── Accent Colors (from reference image) ──
  static const Color accentGreen   = Color(0xFF00E676);  // Primary action — scan button, success states
  static const Color accentTeal    = Color(0xFF26A69A);  // Blood oxygen, secondary metrics
  static const Color accentPink    = Color(0xFFFF4081);  // Heart rate, alerts, deficit warnings
  static const Color accentYellow  = Color(0xFFFFD600);  // Streaks, achievements, lightning bolt
  static const Color accentPurple  = Color(0xFFBB86FC);  // Vitamin tracking, premium features
  static const Color accentOrange  = Color(0xFFFF9100);  // Calorie surplus, fat macro
  static const Color accentCyan    = Color(0xFF00E5FF);  // Hydration, water tracking

  // ── Semantic Colors ──
  static const Color success       = Color(0xFF00E676);  // On target
  static const Color warning       = Color(0xFFFFD600);  // Slightly off
  static const Color danger        = Color(0xFFFF4081);  // Exceeded / deficient
  static const Color info          = Color(0xFF64B5F6);  // Informational

  // ── Text ──
  static const Color textPrimary   = Color(0xFFFFFFFF);  // White — headings, big numbers
  static const Color textSecondary = Color(0xFFB0BEC5);  // Muted grey — labels, descriptions
  static const Color textTertiary  = Color(0xFF607D8B);  // Dimmed — timestamps, hints
  static const Color textDisabled  = Color(0xFF37474F);  // Very dim — disabled states

  // ── Macro Colors (consistent everywhere) ──
  static const Color protein       = Color(0xFF00E676);  // Green
  static const Color carbs         = Color(0xFFFFD600);  // Yellow
  static const Color fat           = Color(0xFFFF9100);  // Orange
  static const Color fiber         = Color(0xFF26A69A);  // Teal
  static const Color calories      = Color(0xFFFF4081);  // Pink

  // ── Activity Ring Colors (from reference) ──
  static const Color ringOuter     = Color(0xFFFF4081);  // Calories — outermost ring
  static const Color ringMiddle    = Color(0xFF00E676);  // Protein — middle ring
  static const Color ringInner     = Color(0xFF00E5FF);  // Water — innermost ring
}
```

### Gradient Definitions

```dart
class SwaqGradients {
  // Card background gradient — subtle top-left to bottom-right
  static const LinearGradient cardGlass = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0x331A1F2B),  // 20% card color
      Color(0x1A0A0E14),  // 10% bg secondary
    ],
  );

  // Scan button gradient — the hero CTA
  static const LinearGradient scanButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF00E676),  // Green
      Color(0xFF00C853),  // Deeper green
    ],
  );

  // Calorie progress ring gradient
  static const SweepGradient calorieRing = SweepGradient(
    colors: [
      Color(0xFFFF4081),  // Pink start
      Color(0xFFFF9100),  // Orange mid
      Color(0xFFFFD600),  // Yellow end
    ],
  );

  // Accent glow behind important metrics
  static const RadialGradient accentGlow = RadialGradient(
    colors: [
      Color(0x3300E676),  // 20% green
      Color(0x00000000),  // Transparent
    ],
  );
}
```

---

## 3. TYPOGRAPHY

### Font Stack

```yaml
# pubspec.yaml
fonts:
  - family: DM Sans
    fonts:
      - asset: assets/fonts/DMSans-Regular.ttf
      - asset: assets/fonts/DMSans-Medium.ttf
        weight: 500
      - asset: assets/fonts/DMSans-Bold.ttf
        weight: 700
      - asset: assets/fonts/DMSans-Black.ttf
        weight: 900

  - family: JetBrains Mono
    fonts:
      - asset: assets/fonts/JetBrainsMono-Bold.ttf
        weight: 700
```

### Type Scale

```dart
class SwaqTypography {
  // ── Hero Numbers (big stats like "1,847 cal", "99%", "24.8") ──
  // CRITICAL: These are the most important elements on every screen
  static const TextStyle heroNumber = TextStyle(
    fontFamily: 'DM Sans',
    fontSize: 48,
    fontWeight: FontWeight.w900,   // Black weight
    color: SwaqColors.textPrimary,
    height: 1.0,                    // Tight line height for numbers
    letterSpacing: -2,              // Negative tracking for large numbers
  );

  // ── Large Stats (secondary numbers like "142g protein", "0 Day") ──
  static const TextStyle largeStat = TextStyle(
    fontFamily: 'DM Sans',
    fontSize: 32,
    fontWeight: FontWeight.w700,
    color: SwaqColors.textPrimary,
    height: 1.1,
    letterSpacing: -1,
  );

  // ── Medium Stats (card values like "99 bpm") ──
  static const TextStyle mediumStat = TextStyle(
    fontFamily: 'DM Sans',
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: SwaqColors.textPrimary,
    height: 1.2,
  );

  // ── Section Headers ("SLEEP", "HEART RATE", "BLOOD OXYGEN") ──
  // CRITICAL: These are UPPERCASE, small, muted — labels not headings
  static const TextStyle sectionLabel = TextStyle(
    fontFamily: 'DM Sans',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: SwaqColors.textTertiary,
    letterSpacing: 1.5,             // Wide tracking for uppercase labels
    // Always use .toUpperCase() when displaying
  );

  // ── Body Text ──
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: 'DM Sans',
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: SwaqColors.textSecondary,
    height: 1.5,
  );

  // ── Caption / Timestamp ("Last measured 5 Feb'26") ──
  static const TextStyle caption = TextStyle(
    fontFamily: 'DM Sans',
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: SwaqColors.textTertiary,
    height: 1.4,
  );

  // ── Monospace Numbers (for counters, timers) ──
  static const TextStyle monoNumber = TextStyle(
    fontFamily: 'JetBrains Mono',
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: SwaqColors.textPrimary,
  );

  // ── Button Text ──
  static const TextStyle buttonPrimary = TextStyle(
    fontFamily: 'DM Sans',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: SwaqColors.bgPrimary,    // Dark text on green button
    letterSpacing: 0.5,
  );

  // ── Tab/Nav Labels ──
  static const TextStyle navLabel = TextStyle(
    fontFamily: 'DM Sans',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: SwaqColors.textTertiary,
  );
}
```

### Typography Rules

- **Big numbers are ALWAYS the hero.** Calories, weight, BMI, percentages — these should be the largest element on their card. Minimum 24px, hero stats at 48px.
- **Labels are whispers.** Section labels like "CALORIES", "PROTEIN" are small (11px), uppercase, wide-tracked, and muted. They guide the eye but don't compete.
- **Units are smaller.** "1,847 **cal**" — the "cal" is 50% the size of the number and uses `textTertiary` color.
- **Never center-align paragraphs.** Left-align body text. Only center single values or very short labels.
- **Commas in thousands.** Always format: 1,847 not 1847. Use `intl` package for number formatting.

---

## 4. GLASSMORPHIC CARD SYSTEM

This is the **signature visual element** of Swaq. Every data container uses this style.

### Base Glass Card

```dart
// SwaqCard — the foundational container for ALL content blocks
//
// Visual characteristics:
//   - Semi-transparent dark fill (NOT solid)
//   - 1px border with 15-20% white opacity
//   - 24px border radius
//   - Subtle inner glow at top-left (simulates light source)
//   - BackdropFilter with slight blur (if content scrolls behind)
//   - Consistent 20px internal padding
//
// Implementation approach:
Container(
  decoration: BoxDecoration(
    // Glass fill — dark with transparency
    gradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0x4D1A2332),   // ~30% opacity, slight blue
        Color(0x331A1F2B),   // ~20% opacity
      ],
    ),
    // Frosted border
    border: Border.all(
      color: Color(0x20FFFFFF),  // 12% white
      width: 1,
    ),
    borderRadius: BorderRadius.circular(24),
  ),
  // Optional: ClipRRect + BackdropFilter for true glass blur
)
```

### Card Variants

```
┌──────────────────────────────────────────────────┐
│ METRIC CARD (half-width, square-ish)             │
│                                                  │
│ Uses: Sleep, Heart Rate, Blood Oxygen, BMI,      │
│       Daily macro breakdown, vitamin cards       │
│                                                  │
│ Layout:                                          │
│   ┌────────────────────┐                         │
│   │ SECTION LABEL    🎨│  ← icon/illustration    │
│   │                    │     in top-right         │
│   │ 99                 │  ← hero number           │
│   │ bpm                │  ← unit, smaller          │
│   │                    │                           │
│   │ Last measured...   │  ← caption at bottom      │
│   └────────────────────┘                           │
│                                                    │
│ Grid: 2 columns, 12px gap                          │
│ Aspect ratio: ~1:1.1 (slightly taller than wide)   │
└──────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────┐
│ FULL-WIDTH CARD (spans entire width)             │
│                                                  │
│ Uses: Weekly rings, Calorie summary, Meal card,  │
│       Streak counter, Today's progress           │
│                                                  │
│ Layout:                                          │
│   ┌────────────────────────────────────┐         │
│   │ Weekly activity rings row          │         │
│   │ ○ ○ ○ ○ ○ ○ ○                     │         │
│   │ T F S S M T W                      │         │
│   │                                    │         │
│   │ ⚡ 0 Day        🕐 1 Day           │         │
│   │   Current streak   Longest streak  │         │
│   └────────────────────────────────────┘         │
└──────────────────────────────────────────────────┘

┌──────────────────────────────────────────────────┐
│ MEAL RESULT CARD (after photo scan)              │
│                                                  │
│ Uses: Scanned meal result, meal history item     │
│                                                  │
│ Layout:                                          │
│   ┌────────────────────────────────────┐         │
│   │ [Photo]  Chicken Biryani      ✓ AI│         │
│   │          342 cal  |  28g P        │         │
│   │          45g C    |  12g F        │         │
│   │──────────────────────────────────│         │
│   │ 🟢 Vitamin C: 15%  🟡 Iron: 8%  │         │
│   │ 🔴 B12: 3%         🟢 Zinc: 22% │         │
│   └────────────────────────────────────┘         │
└──────────────────────────────────────────────────┘
```

### Card Interaction States

```
Default:    border: 12% white, fill: 30% dark
Pressed:    border: 25% white, fill: 40% dark, scale(0.98) with 100ms spring
Long Press: border: accent color at 40%, subtle glow pulse
Disabled:   border: 8% white, fill: 15% dark, content at 40% opacity
```

---

## 5. ICONOGRAPHY & ILLUSTRATIONS

### Icon Style

- **Line icons**, 1.5px stroke weight, rounded caps
- Use `lucide_icons` package (NOT Material Icons — they look too corporate)
- Icon size: 20px in cards, 24px in navigation, 28px in headers
- Icon color: `textSecondary` by default, accent color when active/highlighted
- **Colored circular icon badges**: Icon inside a colored circle with 15% opacity fill (like the ⚡ streak icon in the reference)

### Accent Icon Badges

```dart
// The colored circular icon from the reference image
// (yellow lightning bolt on dark-yellow circle, green clock on dark-green circle)
Container(
  width: 48,
  height: 48,
  decoration: BoxDecoration(
    color: accentColor.withOpacity(0.15),  // 15% of accent
    shape: BoxShape.circle,
  ),
  child: Icon(
    iconData,
    color: accentColor,
    size: 22,
  ),
)
```

### Illustrations in Cards

The reference shows stylized illustrations in cards (Zzz for sleep, heartbeat wave, thermometer, weight scale). In Swaq:

- Use **simple SVG illustrations** or **Lottie animations** inside metric cards
- Position: bottom-right of card, partially clipped (extends beyond padding)
- Opacity: 60-80% so they don't compete with data
- Color: Match the card's accent color
- Size: ~60% of card height

Specific illustrations needed:
```
Home Screen:
  - 🔥 Flame animation — calories burned
  - 💧 Water droplet — hydration
  - 🏋️ Dumbbell — protein
  - 🌾 Grain — carbs

Meal Scan:
  - 📸 Camera with scan lines — scanning state
  - ✨ Sparkle burst — scan complete
  - 🍽️ Plate with checkmark — meal logged

Dashboard:
  - 📊 Mini chart — weekly trends
  - 🎯 Target/bullseye — goals
  - 🏆 Trophy — achievements
```

---

## 6. SCREEN-BY-SCREEN UI SPECIFICATION

### 6.1 — Splash Screen

```
┌─────────────────────────────┐
│                             │
│                             │
│                             │
│         [Swaq Logo]         │  ← Animated: fade in + slight scale
│                             │
│      "Snap. Swaq. Slay."   │  ← Fade in 300ms after logo
│                             │
│                             │
│         [Loading...]        │  ← Subtle pulsing dot animation
│                             │
└─────────────────────────────┘

Background: Pure black (#000000)
Logo: White "Swaq" text or custom logo
Duration: 1.5-2 seconds, then slide-up transition to next screen
```

### 6.2 — Onboarding (First Launch Only)

```
3 swipeable pages with PageView:

Page 1: "Snap Your Meal"
  - Hero: Phone illustration with camera viewfinder
  - Accent: Green glow
  - Text: "Take a photo. We handle the rest."

Page 2: "Know Every Nutrient"
  - Hero: Circular nutrition breakdown illustration
  - Accent: Multi-color (macro colors)
  - Text: "Calories, protein, vitamins, minerals — all in one snap."

Page 3: "Own Your Swaq"
  - Hero: Progress chart going up
  - Accent: Yellow/gold
  - Text: "Set goals. Track progress. Slay your nutrition."

Bottom: Dot indicators + "Get Started" button (green gradient)
Background: Black with subtle radial gradient glow matching accent color
Skip button: Top right, muted text
```

### 6.3 — Home Screen (Main Dashboard)

This is the **most important screen**. It should feel like the reference image — a health dashboard with glass cards.

```
┌─────────────────────────────────┐
│ ← No traditional AppBar         │
│                                 │
│  Good evening, Aryan 👋         │  ← Greeting (time-aware)
│  Tuesday, 4 March               │  ← Date in muted text
│                                 │
│ ┌─────────────────────────────┐ │
│ │   ◉ Calorie Ring            │ │  ← Animated circular progress
│ │                             │ │
│ │      1,247                  │ │  ← Hero number (consumed)
│ │      of 2,100 cal           │ │  ← Target in muted text
│ │                             │ │
│ │  🟢 P: 82g  🟡 C: 145g  🟠 F: 48g │ │  ← Macro bar below ring
│ └─────────────────────────────┘ │
│                                 │
│  ┌──── SCAN BUTTON ───────┐    │  ← Floating, always visible
│  │  📸  Scan Your Meal     │    │  ← Green gradient, rounded
│  └────────────────────────┘    │
│                                 │
│  Today's Meals                  │  ← Section header
│  ┌──────────┐ ┌──────────┐    │
│  │ Breakfast │ │ Lunch    │    │  ← Meal cards (scrollable)
│  │ 420 cal   │ │ 527 cal  │    │
│  │ 8:30 AM   │ │ 1:15 PM  │    │
│  └──────────┘ └──────────┘    │
│                                 │
│  Nutrition Snapshot             │  ← Section header
│  ┌──────────┐ ┌──────────┐    │
│  │ VITAMIN C │ │ IRON     │    │  ← 2-column metric cards
│  │ 65%       │ │ 42%      │    │
│  │ ████░░░░  │ │ ███░░░░░ │    │  ← Thin progress bar
│  └──────────┘ └──────────┘    │
│  ┌──────────┐ ┌──────────┐    │
│  │ CALCIUM  │ │ PROTEIN  │    │
│  │ 38%      │ │ 78%      │    │
│  └──────────┘ └──────────┘    │
│                                 │
│  Weekly Streak                  │
│  ┌─────────────────────────┐   │
│  │ ○ ○ ○ ● ● ○ ○          │   │  ← Activity rings per day
│  │ M T W T F S S           │   │
│  │                         │   │
│  │ ⚡ 2 Day  🕐 5 Day      │   │  ← Current / longest streak
│  └─────────────────────────┘   │
│                                 │
│ ┌─────┬──────┬──────┬─────┐    │
│ │ 🏠  │  📸  │  📊  │ 👤  │    │  ← Bottom nav
│ │Home │ Scan │Stats │ Me  │    │
│ └─────┴──────┴──────┴─────┘    │
└─────────────────────────────────┘
```

**Key Home Screen Rules:**
- The calorie ring is the HERO — largest element, center of attention
- The scan button is ALWAYS visible (sticky or prominent placement)
- Cards scroll vertically with smooth physics
- Greeting changes by time: "Good morning" / "Good afternoon" / "Good evening"
- If no meals logged, show an encouraging empty state: "Your plate is empty. Time to Swaq! 📸"

### 6.4 — Scan Screen (Camera)

```
┌─────────────────────────────────┐
│                                 │
│  ┌─────────────────────────┐   │
│  │                         │   │
│  │                         │   │
│  │    [CAMERA PREVIEW]     │   │  ← Full bleed, edge-to-edge
│  │                         │   │
│  │    ┌ ─ ─ ─ ─ ─ ┐      │   │  ← Animated corner brackets
│  │    │             │      │   │     (scan target area)
│  │    │   Center    │      │   │
│  │    │   your meal │      │   │
│  │    └ ─ ─ ─ ─ ─ ┘      │   │
│  │                         │   │
│  └─────────────────────────┘   │
│                                 │
│  ┌─────────────────────────┐   │  ← Bottom sheet (glass)
│  │                         │   │
│  │   ( ◉ Capture )         │   │  ← Large circular shutter
│  │                         │   │
│  │  🖼️ Gallery  ⚡ Flash   │   │  ← Secondary actions
│  │                         │   │
│  │  Meal type: [Lunch ▼]   │   │  ← Dropdown selector
│  └─────────────────────────┘   │
└─────────────────────────────────┘

Scanning State (after capture):
  - Photo freezes
  - Animated scan line sweeps top to bottom (green, glowing)
  - Corner brackets pulse
  - Bottom sheet shows: "Analyzing your meal..." with shimmer skeleton
  - 2-3 second transition to results
```

### 6.5 — Scan Results Screen

```
┌─────────────────────────────────┐
│ ← Back              Edit ✏️     │
│                                 │
│  ┌─────────────────────────┐   │
│  │     [Meal Photo]        │   │  ← Rounded corners, 200px height
│  │                         │   │
│  └─────────────────────────┘   │
│                                 │
│  Chicken Biryani               │  ← Meal name (AI detected)
│  Lunch • Identified by Gemini  │  ← Meal type + AI badge
│                                │
│  ┌─────────────────────────┐   │
│  │     542                 │   │  ← HERO calorie number
│  │     calories            │   │
│  │                         │   │
│  │  ┌─────┬─────┬─────┐   │   │
│  │  │ 32g │ 65g │ 18g │   │   │  ← Macro pills
│  │  │ Pro │ Carb│ Fat │   │   │
│  │  │ 🟢  │ 🟡  │ 🟠  │   │   │  ← Color-coded
│  │  └─────┴─────┴─────┘   │   │
│  └─────────────────────────┘   │
│                                │
│  Food Items                    │  ← Expandable list
│  ┌─────────────────────────┐   │
│  │ Basmati Rice   280 cal  │   │  ← Tap to see nutrition detail
│  │ 150g • 92% conf         │   │
│  ├─────────────────────────┤   │
│  │ Chicken Curry  195 cal  │   │
│  │ 120g • 88% conf         │   │
│  ├─────────────────────────┤   │
│  │ Raita          67 cal   │   │
│  │ 80g • 85% conf          │   │
│  └─────────────────────────┘   │
│                                │
│  Vitamins & Minerals           │
│  ┌──────────┐ ┌──────────┐    │
│  │ Vit C    │ │ Iron     │    │  ← Grid of micronutrient cards
│  │ 12% DV   │ │ 18% DV   │    │
│  └──────────┘ └──────────┘    │
│                                │
│  ┌─────────────────────────┐   │
│  │   ✅ Log This Meal       │   │  ← Primary CTA (green)
│  └─────────────────────────┘   │
│  ┌─────────────────────────┐   │
│  │   🔄 Rescan              │   │  ← Secondary (outlined)
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

### 6.6 — Profile / Me Screen

```
┌─────────────────────────────────┐
│                                 │
│     [Avatar Circle]             │  ← Initials or photo
│     Aryan Sharma                │
│     aryan@email.com             │
│                                 │
│  ┌─────────────────────────┐   │
│  │ BMI        │ Goal       │   │
│  │ 24.8       │ Lose       │   │  ← From reference: big BMI number
│  │ Normal ✓   │ Weight     │   │
│  └─────────────────────────┘   │
│                                 │
│  Body Stats                    │
│  ┌─────────────────────────┐   │
│  │ Height: 175 cm          │   │
│  │ Weight: 76 kg           │   │
│  │ Age: 24                 │   │
│  │ Activity: Moderate      │   │
│  └─────────────────────────┘   │
│                                 │
│  Daily Targets                 │
│  ┌─────────────────────────┐   │
│  │ Calories  2,100 cal     │   │
│  │ Protein   140g          │   │
│  │ Carbs     230g          │   │
│  │ Fat       70g           │   │
│  └─────────────────────────┘   │
│                                 │
│  [ Edit Profile ]              │
│  [ Settings ⚙️ ]               │
│  [ Sign Out ]                  │
└─────────────────────────────────┘
```

### 6.7 — Stats / Trends Screen

```
┌─────────────────────────────────┐
│  Stats                         │
│  [Daily] [Weekly] [Monthly]    │  ← Pill-style tab selector
│                                │
│  ┌─────────────────────────┐   │
│  │  Calorie Trend (7 days) │   │  ← Line chart with gradient fill
│  │  ╱╲  ╱╲                 │   │
│  │ ╱  ╲╱  ╲____           │   │     Green = under target
│  │                         │   │     Pink = over target
│  │  M  T  W  T  F  S  S   │   │
│  └─────────────────────────┘   │
│                                │
│  Macro Breakdown               │
│  ┌─────────────────────────┐   │
│  │  [Donut Chart]          │   │  ← Animated donut
│  │  P: 30% | C: 48% | F: 22% │ │
│  └─────────────────────────┘   │
│                                │
│  Micronutrient Heatmap         │
│  ┌─────────────────────────┐   │
│  │ Vit A  ████████░░  82%  │   │  ← Horizontal bars
│  │ Vit C  ██████░░░░  62%  │   │     Green > 80%
│  │ Iron   ███░░░░░░░  35%  │   │     Yellow 50-80%
│  │ B12    █░░░░░░░░░  12%  │   │     Red < 50%
│  │ Zinc   ███████░░░  74%  │   │
│  └─────────────────────────┘   │
│                                │
│  AI Insights                   │
│  ┌─────────────────────────┐   │
│  │ 💡 "You've been low on  │   │  ← Recommendation card
│  │ Vitamin B12 for 5 days. │   │
│  │ Try eggs, paneer, or    │   │
│  │ fortified cereals."     │   │
│  └─────────────────────────┘   │
└─────────────────────────────────┘
```

---

## 7. COMPONENT LIBRARY

### Circular Progress Ring

```
Used for: Calorie tracking, macro percentages, daily goals
Style:
  - Track: 8% white on dark background
  - Progress: Gradient stroke (accent color → lighter shade)
  - Stroke width: 10-12px for main ring, 6px for smaller rings
  - Rounded stroke caps (StrokeCap.round)
  - Animated from 0 to current value on screen enter (800ms, easeOutCubic)
  - Center content: Big number + unit text below
```

### Macro Pill Row

```
Three colored pills in a row showing P / C / F
Each pill:
  - Background: macro color at 15% opacity
  - Text: "{amount}g" in macro color, bold
  - Label: "Pro" / "Carb" / "Fat" below in muted text
  - Border radius: 16px
  - Horizontal arrangement with 8px gaps
```

### Progress Bar (Thin)

```
Used for: Micronutrient DV%, daily targets
Style:
  - Height: 4px
  - Background track: 10% white
  - Fill: Accent color with rounded caps
  - Animated on appearance
  - Color changes by percentage:
      0-30%   → danger (pink)
      31-70%  → warning (yellow)
      71-100% → success (green)
      >100%   → purple (exceeded)
```

### Floating Action Button (Scan)

```
The most important interactive element in the app.
Style:
  - Width: Full width minus 40px margin (NOT a small circle FAB)
  - Height: 56px
  - Background: Green gradient (scanButton)
  - Border radius: 28px (fully rounded)
  - Shadow: Green glow (0, 4, 20, green at 30%)
  - Icon: Camera icon on left + "Scan Your Meal" text
  - Animation: Subtle pulse glow every 3 seconds when idle
  - Press: Scale to 0.96, haptic feedback (HapticFeedback.mediumImpact)
```

### Bottom Navigation Bar

```
Style (matching reference):
  - Background: bgSecondary with glass effect (NOT default Material)
  - Border top: 1px at 10% white
  - 4 items: Home, Scan, Stats, Me
  - Active: accent green icon + label
  - Inactive: textTertiary
  - Center item (Scan) can optionally be elevated/highlighted
  - No labels on inactive items (icon only) — labels appear on active
  - Height: 64px + safe area padding
```

### Shimmer Loading Skeleton

```
Used when: Waiting for AI scan results, loading dashboard data
Style:
  - Base color: bgCard
  - Shimmer highlight: glassBorder sweeping left to right
  - Border radius matches the element being loaded
  - Duration: 1.5s per sweep
  - Use for: Number placeholders, card content, image areas
```

### Empty States

```
Style:
  - Centered vertically in available space
  - Illustration: 120px, muted accent color at 30%
  - Title: mediumStat style
  - Description: bodyMedium style, max 2 lines
  - CTA button: Green outlined or filled

Examples:
  No meals today: "Your plate is empty. Time to Swaq! 📸" + Scan button
  No profile: "Set up your profile for personalized targets" + Setup button
  No data for stats: "Log a few meals to see your trends" + Scan button
```

---

## 8. ANIMATION SPEC

### Page Transitions

```
Forward navigation: Slide up from bottom + fade in (300ms, easeOutCubic)
Back navigation: Slide down + fade out (250ms, easeInCubic)
Tab switches: Cross-fade (200ms)
Modal/bottom sheet: Slide up with spring physics (damping: 0.8)
```

### Micro-Interactions

```
Card tap:      Scale to 0.97 (100ms) → back to 1.0 (150ms, spring)
Button press:  Scale to 0.95 (80ms) + haptic light
Scan complete: Confetti/sparkle burst (Lottie, 1 second)
Number change: CountUp animation from old value to new (600ms, easeOutExpo)
Ring fill:     Sweep from 0% to value% (800ms, easeOutCubic) on first appearance
Pull refresh:  Custom green spinner (NOT default Material indicator)
```

### Scan Flow Animations

```
1. Camera open:     Viewfinder brackets animate in from corners (300ms)
2. Photo captured:  Flash overlay (white, 100ms) + shutter sound
3. Scanning:        Green line sweeps top-to-bottom (1.5s, repeating)
                    Shimmer skeleton for results below
4. Results ready:   Line stops → brackets pulse → results slide up
5. Food items:      Staggered fade-in, 100ms delay between each item
```

---

## 9. SPACING & LAYOUT

### Spacing Scale

```dart
class SwaqSpacing {
  static const double xs  = 4;
  static const double sm  = 8;
  static const double md  = 12;
  static const double lg  = 16;
  static const double xl  = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  // Screen padding (horizontal)
  static const double screenPadding = 20;

  // Card internal padding
  static const double cardPadding = 20;

  // Gap between cards in grid
  static const double cardGap = 12;

  // Section spacing (between content groups)
  static const double sectionGap = 28;
}
```

### Layout Grid

```
Screen width: 100%
Content padding: 20px left + 20px right
Card grid: 2 columns, 12px gap
Full-width cards: span both columns
Card border radius: 24px
Card internal padding: 20px

Vertical rhythm:
  - 28px between sections
  - 12px between cards in same section
  - 8px between label and content within a card
  - 4px between number and unit
```

### Safe Areas

```
Top: StatusBar height + 16px
Bottom: NavigationBar height (64px) + system gesture area + 16px
```

---

## 10. DARK THEME ONLY

Swaq v1 is **dark theme ONLY**. This is not a limitation — it's a brand decision.

### Why Dark Only

1. **AMOLED screens**: Most Indian GenZ phones have AMOLED. True black = battery savings + infinite contrast
2. **Brand identity**: The dark glassmorphic look IS the brand. A light version would lose the premium feel
3. **Food photos pop**: Colorful food photos look dramatically better on dark backgrounds
4. **Health app convention**: Smartwatch apps (our reference) are universally dark
5. **Reduced scope**: One perfect theme > two mediocre ones

### Dark Theme Configuration

```dart
ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: SwaqColors.bgPrimary,
  colorScheme: ColorScheme.dark(
    primary: SwaqColors.accentGreen,
    secondary: SwaqColors.accentTeal,
    surface: SwaqColors.bgCard,
    error: SwaqColors.danger,
  ),
  // Override ALL default Material styles
  appBarTheme: AppBarTheme(
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,  // NO shadow on scroll
  ),
  // ... override everything else to match Swaq design system
)
```

---

## 11. STATE MANAGEMENT & ARCHITECTURE

### Recommended: Riverpod 2.0

```
lib/
├── main.dart
├── app.dart                          # MaterialApp + theme + routing
│
├── core/
│   ├── theme/
│   │   ├── swaq_colors.dart          # Color constants
│   │   ├── swaq_typography.dart      # Text styles
│   │   ├── swaq_spacing.dart         # Spacing constants
│   │   └── swaq_theme.dart           # ThemeData assembly
│   ├── router/
│   │   └── app_router.dart           # GoRouter configuration
│   ├── network/
│   │   └── api_client.dart           # Dio + interceptors
│   └── constants/
│       └── app_constants.dart        # RDA values, limits, etc.
│
├── features/
│   ├── auth/
│   │   ├── screens/                  # Login, Register, Onboarding
│   │   ├── widgets/                  # Auth-specific widgets
│   │   └── providers/               # Auth state providers
│   │
│   ├── home/
│   │   ├── screens/
│   │   │   └── home_screen.dart      # Main dashboard
│   │   ├── widgets/
│   │   │   ├── calorie_ring.dart     # Animated circular progress
│   │   │   ├── macro_pills.dart      # P/C/F colored pills
│   │   │   ├── meal_card.dart        # Logged meal summary
│   │   │   ├── nutrient_card.dart    # Vitamin/mineral metric
│   │   │   └── streak_card.dart      # Weekly streak with rings
│   │   └── providers/
│   │       └── dashboard_provider.dart
│   │
│   ├── scan/
│   │   ├── screens/
│   │   │   ├── camera_screen.dart    # Camera with viewfinder
│   │   │   └── results_screen.dart   # AI scan results
│   │   ├── widgets/
│   │   │   ├── scan_overlay.dart     # Animated brackets + scan line
│   │   │   ├── food_item_card.dart   # Individual food breakdown
│   │   │   └── nutrient_grid.dart    # Vitamin/mineral grid
│   │   └── providers/
│   │       └── scan_provider.dart
│   │
│   ├── stats/
│   │   ├── screens/
│   │   │   └── stats_screen.dart     # Trends + charts
│   │   ├── widgets/
│   │   │   ├── calorie_chart.dart    # 7-day line chart
│   │   │   ├── macro_donut.dart      # Macro breakdown donut
│   │   │   └── nutrient_heatmap.dart # Micronutrient bars
│   │   └── providers/
│   │       └── stats_provider.dart
│   │
│   └── profile/
│       ├── screens/
│       │   ├── profile_screen.dart   # View profile + BMI
│       │   └── edit_profile_screen.dart
│       ├── widgets/
│       └── providers/
│
├── shared/
│   ├── widgets/
│   │   ├── swaq_card.dart            # Glassmorphic card base
│   │   ├── swaq_button.dart          # Primary/secondary buttons
│   │   ├── swaq_bottom_nav.dart      # Custom bottom navigation
│   │   ├── swaq_progress_bar.dart    # Thin colored progress bar
│   │   ├── swaq_shimmer.dart         # Loading skeleton
│   │   ├── swaq_empty_state.dart     # Empty state pattern
│   │   └── swaq_icon_badge.dart      # Colored circular icon
│   └── models/
│       ├── user_model.dart
│       ├── meal_model.dart
│       └── nutrition_model.dart
│
└── gen/                              # Auto-generated (assets, etc.)
```

---

## 12. KEY FLUTTER PACKAGES

```yaml
dependencies:
  flutter:
    sdk: flutter

  # State Management
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1

  # Routing
  go_router: ^14.8.1

  # Networking
  dio: ^5.7.0
  retrofit: ^4.4.1

  # Camera
  camera: ^0.11.0+2

  # Image Processing
  image_picker: ^1.1.2
  image_cropper: ^8.0.2

  # Charts
  fl_chart: ^0.70.2              # Beautiful dark-theme-friendly charts

  # Animations
  lottie: ^3.3.1                 # Lottie animations (scan, confetti)
  flutter_animate: ^4.5.2        # Declarative animations
  shimmer: ^3.0.0                # Loading skeletons

  # Icons
  lucide_icons: ^0.257.0         # Line icons (NOT Material)

  # UI Utilities
  blur: ^4.0.0                   # Glassmorphic blur
  cached_network_image: ^3.4.1   # Image caching
  flutter_svg: ^2.0.17           # SVG illustrations

  # Storage
  shared_preferences: ^2.3.4
  flutter_secure_storage: ^9.2.3 # Token storage

  # Utilities
  intl: ^0.19.0                  # Number/date formatting
  permission_handler: ^11.3.1    # Camera permissions
```

---

## 13. RESPONSIVE DESIGN RULES

### Device Targets

```
Primary:   Android phones 360-412dp width (India market: Redmi, Samsung M/A series, Realme)
Secondary: iPhone SE to iPhone 15 Pro Max (375-430pt width)
Stretch:   Tablets (NOT a priority for v1 — phones only)
```

### Adaptation Rules

```
Small phones (< 360dp):
  - Hero numbers: 40px instead of 48px
  - Card padding: 16px instead of 20px
  - Screen padding: 16px instead of 20px

Regular phones (360-400dp):
  - Default sizing as specified

Large phones (> 400dp):
  - Can show 2.5 metric cards in a row
  - Extra breathing room between sections
```

### Text Scaling

```
Respect system font size with maximum bounds:
  textScaleFactor: clamp(0.85, MediaQuery.textScaleFactorOf(context), 1.3)

This ensures:
  - Accessibility users can enlarge text
  - But heroNumber doesn't become 80px and break layouts
```

---

## 14. PERFORMANCE RULES

- **60 FPS always.** Test on mid-range phones (Redmi Note series). If it drops frames, simplify.
- **Lazy load everything below the fold.** Home screen should render the calorie ring first, then load sections as user scrolls.
- **Cache food photos aggressively.** Use `cached_network_image` with 30-day cache.
- **Precompile shaders.** Run `flutter build apk --bundle-sksl-path` for smooth first-launch.
- **Image size limits.** Resize captured photos to 1536px max before upload. Never display full-resolution in lists.
- **Avoid `BackdropFilter` on scrolling lists.** It's expensive. Use pre-rendered glass textures for list items, reserve real blur for static cards only.
- **Use `const` constructors** everywhere possible to reduce rebuilds.
- **Minimize `setState`.** Use Riverpod for all non-trivial state. `setState` only for local animation state.

---

## 15. ACCESSIBILITY

Even though the app is dark-themed and visually rich, accessibility matters:

- **Contrast ratio**: All text meets WCAG AA (4.5:1 for body, 3:1 for large text) against dark backgrounds
- **Touch targets**: Minimum 48x48dp for all interactive elements
- **Semantic labels**: Every icon, chart, and progress ring has a `Semantics` wrapper with descriptive label
- **Screen reader**: Test with TalkBack (Android) — all data should be readable
- **Reduce motion**: Check `MediaQuery.disableAnimationsOf(context)` — skip animations for users who prefer reduced motion
- **Color-blind safe**: Never rely on color alone — pair colors with icons, labels, or patterns

---

## 16. BUILD ORDER FOR FLUTTER APP

```
Sprint 1 (Week 1-2): Foundation
  ├── [1] Project setup + theme system (colors, typography, spacing)
  ├── [2] SwaqCard component (glassmorphic base)
  ├── [3] Custom BottomNavigationBar
  ├── [4] Routing with GoRouter (all screens as placeholders)
  └── [5] Splash screen + onboarding flow

Sprint 2 (Week 3-4): Core Screens
  ├── [6] Home screen layout with calorie ring
  ├── [7] Macro pills + progress bar components
  ├── [8] Camera screen with custom viewfinder overlay
  ├── [9] Scan results screen with food item cards
  └── [10] API integration (connect to Swaq backend)

Sprint 3 (Week 5-6): Data & Polish
  ├── [11] Profile screen + edit flow
  ├── [12] Stats screen with fl_chart integration
  ├── [13] Meal history + daily/weekly views
  ├── [14] Shimmer loading states everywhere
  ├── [15] Empty states for all screens
  └── [16] Animation polish (scan flow, number counters, page transitions)

Sprint 4 (Week 7-8): Production
  ├── [17] Auth flow (login/register/token refresh)
  ├── [18] Error handling + offline states
  ├── [19] Performance optimization + shader warmup
  └── [20] Testing on 3+ device sizes
```

---

*This document is the single source of truth for Swaq's visual identity.*
*Every screen, every component, every animation — it starts here.*
*When in doubt, look at the reference image and ask: "Does this feel premium, dark, and alive?"*

*Last updated: March 2026*